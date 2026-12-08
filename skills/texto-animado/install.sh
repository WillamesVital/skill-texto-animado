#!/usr/bin/env bash
# Instala as dependências da skill texto-animado (rode uma vez).
set -e
cd "$(dirname "$0")"
command -v ffmpeg >/dev/null || { echo "Instale o ffmpeg (brew install ffmpeg / apt install ffmpeg / winget install ffmpeg)"; exit 1; }
command -v node >/dev/null || { echo "Instale o Node.js 18+ (nodejs.org)"; exit 1; }
python3 -m pip install -q faster-whisper mediapipe pillow numpy
npm install --silent playwright
npx playwright install chromium
# Linux sem interface: o MediaPipe precisa de libEGL (sudo apt install libegl1 libgles2)
echo "ok: texto-animado pronto"
