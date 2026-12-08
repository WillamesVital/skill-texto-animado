# matte.py

Recorte da pessoa (MediaPipe), usado pelos estilos "atrás".

Copie o bloco abaixo, sem alterar nada, para `~/.texto-animado/matte.py`.

~~~~python
"""Recorte da pessoa (MediaPipe selfie multiclass), usado pelos estilos "atrás".

Uso: python3 matte.py VIDEO WORKDIR   -> WORKDIR/matte.mp4 (máscara em tons de cinza, mesmo tamanho/fps do vídeo)
"""
import json, os, subprocess, sys, urllib.request

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
MODEL_URL = ("https://storage.googleapis.com/mediapipe-models/image_segmenter/"
             "selfie_multiclass_256x256/float32/latest/selfie_multiclass_256x256.tflite")
MODEL = os.path.join(HERE, "selfie_multiclass_256x256.tflite")


def _model():
    if not os.path.exists(MODEL):
        print("baixando modelo de recorte (16 MB)...")
        urllib.request.urlretrieve(MODEL_URL, MODEL)
    return MODEL


def _segmenter(video_mode):
    import mediapipe as mp
    from mediapipe.tasks import python as mpt
    from mediapipe.tasks.python import vision
    opts = vision.ImageSegmenterOptions(
        base_options=mpt.BaseOptions(model_asset_path=_model()),
        running_mode=vision.RunningMode.VIDEO if video_mode else vision.RunningMode.IMAGE,
        output_confidence_masks=True, output_category_mask=False)
    return mp, vision.ImageSegmenter.create_from_options(opts)


def _person(result):
    # categoria 0 = fundo; pessoa = 1 - fundo
    bg = np.squeeze(result.confidence_masks[0].numpy_view())
    m = 1.0 - bg
    m = np.clip((m - 0.35) / 0.3, 0, 1)  # endurece a borda
    return (m * 255).astype(np.uint8)


def cutout_image(src, dst):
    from PIL import Image
    mp, seg = _segmenter(False)
    img = np.array(Image.open(src).convert("RGB"))
    r = seg.segment(mp.Image(image_format=mp.ImageFormat.SRGB, data=img))
    m = _person(r)
    rgba = np.dstack([img, m])
    Image.fromarray(rgba, "RGBA").save(dst)
    seg.close()


def main():
    video, work = sys.argv[1], sys.argv[2]
    info = json.load(open(os.path.join(work, "info.json")))
    W, H, fps = info["width"], info["height"], info["fps"]
    sw = 540
    sh = int(round(H * sw / W / 2) * 2)
    dec = subprocess.Popen(["ffmpeg", "-nostdin", "-v", "error", "-i", video, "-vf", f"fps={fps},scale={sw}:{sh}",
                            "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    enc = subprocess.Popen(["ffmpeg", "-nostdin", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "gray",
                            "-s", f"{sw}x{sh}", "-r", str(fps), "-i", "-",
                            "-vf", f"scale={W}:{H}:flags=bicubic,gblur=sigma=1.5",
                            "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "12",
                            os.path.join(work, "matte.mp4")], stdin=subprocess.PIPE)
    mp, seg = _segmenter(True)
    n, prev = 0, None
    size = sw * sh * 3
    while True:
        buf = dec.stdout.read(size)
        if len(buf) < size:
            break
        img = np.frombuffer(buf, np.uint8).reshape(sh, sw, 3)
        r = seg.segment_for_video(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.ascontiguousarray(img)),
                                  int(n * 1000 / fps))
        m = _person(r).astype(np.float32)
        if m.shape != (sh, sw):
            from PIL import Image
            m = np.array(Image.fromarray(m.astype(np.uint8)).resize((sw, sh))).astype(np.float32)
        if prev is not None:  # suaviza tremedeira entre quadros
            m = 0.6 * m + 0.4 * prev
        prev = m
        enc.stdin.write(m.astype(np.uint8).tobytes())
        n += 1
        if n % 100 == 0:
            print(f"recorte: {n} quadros")
    seg.close()
    enc.stdin.close()
    enc.wait()
    dec.wait()
    print(f"recorte pronto: {n} quadros -> matte.mp4")


if __name__ == "__main__":
    main()
~~~~
