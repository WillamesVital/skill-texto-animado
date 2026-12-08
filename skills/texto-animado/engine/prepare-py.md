# prepare.py

Passo 1: analisa o vídeo, transcreve palavra a palavra, tira o quadro de referência.

Copie o bloco abaixo, sem alterar nada, para `~/.texto-animado/prepare.py`.

~~~~python
"""Passo 1: analisa o vídeo, extrai áudio, transcreve palavra a palavra e tira um quadro de referência.

Uso: python3 prepare.py VIDEO WORKDIR [--model small] [--lang pt]
Saídas em WORKDIR: info.json, audio.wav, transcript.json, transcript.txt, frame.png, frame-cutout.png
"""
import argparse, json, os, subprocess, sys, wave

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))


def probe(video):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
         "stream=width,height,r_frame_rate:stream_side_data=rotation:format=duration", "-of", "json", video],
        capture_output=True, text=True, check=True).stdout
    d = json.loads(out)
    s = d["streams"][0]
    num, den = s["r_frame_rate"].split("/")
    w, h = int(s["width"]), int(s["height"])
    rot = 0
    for sd in s.get("side_data_list", []) or []:
        rot = int(sd.get("rotation", 0) or 0)
    if abs(rot) in (90, 270):
        w, h = h, w
    fps = float(num) / float(den)
    if fps > 60 or fps < 10:
        fps = 30.0
    return {"width": w, "height": h, "fps": round(fps, 3), "duration": float(d["format"]["duration"])}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("video")
    ap.add_argument("work")
    ap.add_argument("--model", default="small", help="tiny|base|small|medium|large-v3")
    ap.add_argument("--lang", default="pt")
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)

    info = probe(a.video)
    info["video"] = os.path.abspath(a.video)
    json.dump(info, open(os.path.join(a.work, "info.json"), "w"), indent=2)
    print("vídeo:", info)

    wav = os.path.join(a.work, "audio.wav")
    subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-i", a.video, "-vn", "-ac", "1", "-ar", "16000", wav], check=True)

    # quadro de referência (1/3 do vídeo) pra galeria de estilos
    t = max(0.0, info["duration"] / 3)
    frame = os.path.join(a.work, "frame.png")
    subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-ss", f"{t:.2f}", "-i", a.video, "-frames:v", "1", frame], check=True)
    try:
        sys.path.insert(0, HERE)
        from matte import cutout_image
        cutout_image(frame, os.path.join(a.work, "frame-cutout.png"))
    except Exception as e:  # recorte é opcional na galeria
        print("aviso: recorte do quadro falhou:", e)

    # transcrição palavra a palavra (lê o WAV via numpy: evita depender do PyAV)
    from faster_whisper import WhisperModel
    w = wave.open(wav)
    audio = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32) / 32768
    model = WhisperModel(a.model, device="cpu", compute_type="int8")
    segs, _ = model.transcribe(audio, language=a.lang, word_timestamps=True, vad_filter=True)
    out, lines = [], []
    for s in segs:
        words = [{"w": x.word.strip(), "s": round(x.start, 2), "e": round(x.end, 2)} for x in (s.words or [])]
        out.append({"start": round(s.start, 2), "end": round(s.end, 2), "text": s.text.strip(), "words": words})
        lines.append(f"[{s.start:6.2f} → {s.end:6.2f}] {s.text.strip()}")
    json.dump({"segments": out}, open(os.path.join(a.work, "transcript.json"), "w"), ensure_ascii=False, indent=1)
    open(os.path.join(a.work, "transcript.txt"), "w").write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
~~~~
