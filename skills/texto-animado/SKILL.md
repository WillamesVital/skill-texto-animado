---
name: texto-animado
description: Coloca texto animado em vídeo vertical (Reels, TikTok, Shorts) com 20 estilos, incluindo texto atrás da pessoa e legenda palavra por palavra. Use quando pedirem texto animado, legenda animada, "texto atrás de mim" ou edição de texto em vídeo.
---

# Texto animado no vídeo

Você recebe um vídeo da pessoa, transcreve a fala e coloca texto animado em cima, num dos 20 estilos. Fale sempre em pt-BR, frases curtas.

- `ENGINE` = `~/.texto-animado` (no Windows, `%USERPROFILE%\.texto-animado`). É onde o motor fica instalado.
- `WORK` = pasta de trabalho, uma por vídeo, ex. `./texto-animado-work/<nome-do-video>`.

## 0. Preparar o motor (só na primeira vez, ou quando a versão mudar)

A versão deste motor é **1.2.0**. Se `ENGINE/VERSION` não existir ou tiver outra versão:

1. Crie a pasta `ENGINE`.
2. Para cada arquivo da pasta `engine/` desta skill (`prepare-py.md`, `matte-py.md`, `compose-py.md`, `render-mjs.md`, `styles-js.md`, `stage-html.md`, `theme-json.md`), crie em `ENGINE` o arquivo com o nome do título (`prepare.py`, `matte.py`, `compose.py`, `render.mjs`, `styles.js`, `stage.html`, `theme.json`) e o conteúdo exato do bloco de código. Não resuma nem altere o código.
3. Escreva `1.2.0` em `ENGINE/VERSION`.

Se a pessoa já tiver um `ENGINE/theme.json` com cores dela, mantenha o dela.

Depois confira as ferramentas. Se faltar alguma, mostre o link oficial de instalação e espere a pessoa instalar:
- ffmpeg: https://ffmpeg.org/download.html
- Node.js 18 ou mais novo: https://nodejs.org
- Python 3.10 ou mais novo: https://www.python.org/downloads/

Com as três instaladas, instale as bibliotecas (peça autorização antes):

```bash
python3 -m pip install faster-whisper mediapipe pillow numpy
cd ~/.texto-animado && npm install playwright && npx playwright install chromium
```

No Linux sem interface gráfica, o MediaPipe também precisa de `libegl1` e `libgles2` do sistema.

## 1. Peça o vídeo

Pergunte: "Me manda o vídeo (caminho do arquivo ou anexo)." Funciona melhor com vídeo vertical, pessoa falando pra câmera, de 10 s a 90 s, sem texto na tela.

## 2. Processe

```bash
python3 ~/.texto-animado/prepare.py VIDEO WORK --lang pt
node ~/.texto-animado/render.mjs gallery WORK
```

Isso gera `WORK/transcript.txt` (fala com tempo), `WORK/transcript.json` (tempo de cada palavra) e `WORK/gallery.png` (os 20 estilos aplicados num quadro do próprio vídeo). Use `--model medium` se a transcrição vier com erros. A primeira execução baixa o modelo de transcrição.

## 3. A pessoa escolhe o estilo

Mostre `gallery.png` e a transcrição. Pergunte, com as opções numeradas:

1. **Um estilo no vídeo todo** (ex.: 20, legenda palavra por palavra).
2. **Mistura**: ela diz os números (ex.: "1, 2, 17 e 20") e você distribui pelas falas.
3. **Você escolhe**: monta a edição com os estilos que combinam com cada frase.

Se não estiver claro, pergunte também quais palavras destacar e se tem algum ponto na tela pra seta ou etiqueta.

| # | id | nome | uso |
|---|----|------|-----|
| 1 | palavra-gigante | Palavra gigante | 1 palavra de impacto |
| 2 | texto-atras | Texto atrás | palavra grande ATRÁS da pessoa (camada de trás) |
| 3 | texto-vazado | Texto vazado | palavra com eco em contorno |
| 4 | numero-atras | Número atrás | número grande atrás da pessoa, contando |
| 5 | manchete | Manchete correndo | faixas rolando; `sub` = 2ª faixa |
| 6 | manuscrita | Manuscrita | frase curta, tom pessoal |
| 7 | citacao | Citação | frase marcante; `sub` = autor |
| 8 | texto-em-arco | Texto em arco | texto girando em círculo |
| 9 | texto-de-vidro | Texto de vidro | cartão translúcido; `sub` opcional |
| 10 | intertitulo | Intertítulo | tela cheia de capítulo; `sub` = "Parte 2" |
| 11 | seta-com-nota | Seta com nota | aponta pra algo; `x`,`y` = alvo (0 a 1) |
| 12 | etiqueta | Etiqueta | rótulo ligado a um ponto; `x`,`y` = ponto |
| 13 | card | Card | dica/explicação; `tag`, `sub` opcionais |
| 14 | titulo-no-topo | Título no topo | tema fixo no topo; `sub` = série |
| 15 | carimbo | Carimbo | veredito: APROVADO, FUNCIONA, ERRO |
| 16 | terminal | Terminal | comando/prompt digitando; `sub` = nome da janela |
| 17 | marca-texto | Marca-texto | frase com trecho marcado; `highlight` |
| 18 | contador | Contador | número contando; `sub` = rótulo |
| 19 | tag | Tag | etiqueta de seção no canto; `sub` = "#01" |
| 20 | legenda | Legenda palavra por palavra | legenda sincronizada; use `words` |

## 4. Monte o plano

Escreva `WORK/plan.json`:

```json
{ "cues": [
  { "style": "palavra-gigante", "start": 0.0, "end": 1.1, "text": "Gigante" },
  { "style": "texto-atras", "start": 1.1, "end": 2.4, "text": "Atrás" },
  { "style": "legenda", "start": 2.4, "end": 6.0, "text": "", "words": [ {"w":"olha","s":2.45,"e":2.7} ] }
] }
```

Regras:
- `start` e `end` em segundos, tirados de `transcript.json`. Mínimo 0,7 s por item.
- Texto curto: 1 a 3 palavras nos estilos de impacto, até ~8 palavras em card, citação, vidro e marca-texto.
- No máximo 1 estilo da frente por vez. A legenda pode conviver com os estilos de trás (2 e 4).
- `legenda`: copie as palavras de `transcript.json` no intervalo (`w`, `s`, `e`) e corrija erros de transcrição no `w`.
- `y` (0 a 1) muda a altura quando o texto cobriria o rosto. Padrão: frente ~0,6 (peito), trás ~0,3 (atrás da cabeça).
- Parede clara atrás da pessoa: em `texto-atras`, `numero-atras` e `titulo-no-topo` use `"color": "#0B0F1A"` (texto escuro), senão o texto some.
- Intertítulo cobre a tela toda: use só em pausa ou troca de assunto, até 1,5 s.

Confira antes de renderizar (rápido, sobre o quadro de referência):

```bash
node ~/.texto-animado/render.mjs still WORK WORK/check.png 3.2
```

## 5. Renderize

```bash
# só se o plano usar texto-atras ou numero-atras (baixa o modelo de recorte na 1ª vez):
python3 ~/.texto-animado/matte.py VIDEO WORK
node ~/.texto-animado/render.mjs video WORK
python3 ~/.texto-animado/compose.py WORK WORK/final.mp4
```

`--fast` no render deixa mais rápido, com texto um pouco menos nítido. Tempo médio num vídeo de 30 s: recorte ~1 min, texto ~2 min.

## 6. Entregue

Mande `final.mp4` e ofereça ajustes: trocar o estilo de um trecho, mudar texto, altura ou cores. Pra ajustar, edite `plan.json` e rode só o passo 5 de novo (o recorte não precisa refazer).

## Cores

`~/.texto-animado/theme.json` define as cores (padrão: navy, lime e cyan do @willames.ia). Pra usar outra identidade visual, edite só esse arquivo.

Feito por @willames.ia.
