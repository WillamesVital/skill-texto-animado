# compose.py

Montagem final: vídeo + camada de trás + pessoa recortada + camada da frente.

Copie o bloco abaixo, sem alterar nada, para `~/.texto-animado/compose.py`.

~~~~python
"""Passo final: junta vídeo + camada de trás + pessoa recortada + camada da frente.

Uso: python3 compose.py WORKDIR SAIDA.mp4
Precisa de: info.json, front.mov (opcional), back.mov + matte.mp4 (se houver estilo "atrás").
"""
import json, os, subprocess, sys


def main():
    work, out = sys.argv[1], sys.argv[2]
    info = json.load(open(os.path.join(work, "info.json")))
    src = info["video"]
    front = os.path.join(work, "front.mov")
    back = os.path.join(work, "back.mov")
    matte = os.path.join(work, "matte.mp4")
    has_f, has_b = os.path.exists(front), os.path.exists(back)
    if has_b and not os.path.exists(matte):
        sys.exit("falta matte.mp4: rode scripts/matte.py antes (o plano usa estilo 'atrás')")

    inputs = ["-i", src]
    fps = info["fps"]
    chain = [f"[0:v]fps={fps},scale={info['width']}:{info['height']},setsar=1,format=yuv420p[base]"]
    cur = "base"
    idx = 1
    if has_b:
        inputs += ["-i", back, "-i", matte]
        b, m = idx, idx + 1
        idx += 2
        chain += [
            f"[{cur}]split[v1][v2]",
            f"[v1][{b}:v]overlay=shortest=0:eof_action=pass:format=auto[withback]",
            f"[{m}:v]format=gray,scale={info['width']}:{info['height']}[mask]",
            f"[v2]format=yuva420p[v2a]",
            f"[v2a][mask]alphamerge[person]",
            f"[withback][person]overlay=format=auto[c1]",
        ]
        cur = "c1"
    if has_f:
        inputs += ["-i", front]
        chain.append(f"[{cur}][{idx}:v]overlay=eof_action=pass:format=auto[c2]")
        cur = "c2"
        idx += 1
    chain.append(f"[{cur}]format=yuv420p[out]")
    cmd = ["ffmpeg", "-nostdin", "-v", "error", "-y", *inputs, "-filter_complex", ";".join(chain),
           "-map", "[out]", "-map", "0:a?", "-c:v", "libx264", "-preset", "medium", "-crf", "18",
           "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out]
    subprocess.run(cmd, check=True)
    print("pronto:", out)


if __name__ == "__main__":
    main()
~~~~
