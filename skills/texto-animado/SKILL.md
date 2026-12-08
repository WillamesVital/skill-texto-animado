---
name: texto-animado
description: Coloca texto animado em vídeo vertical (Reels, TikTok, Shorts) com 20 estilos, incluindo texto atrás da pessoa e legenda palavra por palavra. Use quando pedirem texto animado, legenda animada, "texto atrás de mim" ou edição de texto em vídeo.
---

# Texto animado no vídeo

Você recebe um vídeo da pessoa, transcreve a fala e coloca texto animado em cima, num dos 20 estilos. Fale sempre em pt-BR, frases curtas.

Pasta da skill = `SKILL_DIR` (onde está este arquivo). Pasta de trabalho = `WORK` (crie uma por vídeo, ex. `./texto-animado-work/<nome>`).

## 0. Dependências (só na primeira vez)

Se `SKILL_DIR/node_modules/playwright` não existir ou `python3 -c "import faster_whisper, mediapipe"` falhar, rode `bash SKILL_DIR/install.sh`. Precisa de ffmpeg, Node 18+ e Python 3.10+.

## 1. Peça o vídeo

Pergunte: "Me manda o vídeo (caminho do arquivo ou anexo)." Funciona melhor com vídeo vertical, pessoa falando pra câmera, de 10 s a 90 s.

## 2. Processe

```bash
python3 SKILL_DIR/scripts/prepare.py VIDEO WORK --lang pt
node SKILL_DIR/engine/render.mjs gallery WORK
```

Isso gera `WORK/transcript.txt` (fala com tempo), `WORK/transcript.json` (tempo por palavra) e `WORK/gallery.png` (os 20 estilos aplicados num quadro do próprio vídeo). Use `--model medium` se a transcrição vier com erros.

## 3. A pessoa escolhe o estilo

Mostre `gallery.png` e a transcrição. Pergunte, com as opções numeradas:

1. **Um estilo no vídeo todo** (ex.: 20, legenda palavra por palavra).
2. **Mistura**: ela diz os números (ex.: "1, 2, 17 e 20") e você distribui pelas falas.
3. **Você escolhe**: monta a edição com os estilos que combinam com cada frase.

Pergunte também, se não estiver claro: quais palavras destacar, e se tem algum número, nome ou alvo na tela (pra seta/etiqueta).

Estilos (id → nome):

| # | id | nome | uso |
|---|----|------|-----|
| 1 | palavra-gigante | Palavra gigante | 1 palavra de impacto |
| 2 | texto-atras | Texto atrás | palavra grande ATRÁS da pessoa (camada de trás) |
| 3 | texto-vazado | Texto vazado | palavra com eco em contorno |
| 4 | numero-atras | Número atrás | número grande atrás da pessoa, contando |
| 5 | manchete | Manchete correndo | faixas rolando, urgência |
| 6 | manuscrita | Manuscrita | frase curta, tom pessoal |
| 7 | citacao | Citação | frase marcante; `sub` = autor |
| 8 | texto-em-arco | Texto em arco | texto girando em círculo |
| 9 | texto-de-vidro | Texto de vidro | cartão translúcido; `sub` opcional |
| 10 | intertitulo | Intertítulo | tela cheia de capítulo; `sub` = "Parte 2" |
| 11 | seta-com-nota | Seta com nota | aponta pra algo; `x`,`y` = alvo (0–1) |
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
- `start`/`end` em segundos, tirados de `transcript.json` (início da palavra falada até o começo da próxima ideia). Mínimo 0,7 s por cue.
- Texto curto: 1–3 palavras nos estilos de impacto, até ~8 palavras em card, citação, vidro e marca-texto.
- No máximo 1 estilo da frente por vez. Legenda pode conviver com estilo de trás (2 e 4), mas não com outro da frente na mesma altura.
- `legenda`: copie as palavras de `transcript.json` no intervalo (`w`, `s`, `e`). Corrija erros de transcrição no `w`.
- `y` (0–1) muda a altura quando o texto cobriria o rosto. Padrão: frente ~0,6 (peito), trás ~0,3 (atrás da cabeça).
- Intertítulo cobre a tela toda: use só em pausa ou troca de assunto, até 1,5 s.

Confira antes de renderizar (rápido, sobre o quadro de referência):

```bash
node SKILL_DIR/engine/render.mjs still WORK WORK/check.png 3.2
```

## 5. Renderize

```bash
# só se o plano usar texto-atras ou numero-atras:
python3 SKILL_DIR/scripts/matte.py VIDEO WORK
node SKILL_DIR/engine/render.mjs video WORK        # --fast = mais rápido, texto um pouco menos nítido
python3 SKILL_DIR/scripts/compose.py WORK WORK/final.mp4
```

Tempo médio (CPU, vídeo de 30 s): recorte ~1 min, texto ~2 min.

## 6. Entregue

Mande `final.mp4` e ofereça ajustes: trocar estilo de um trecho, mudar texto, mudar altura, trocar cores. Para ajustar, edite `plan.json` e rode de novo só o passo 5 (o recorte não precisa refazer).

## Cores

`SKILL_DIR/theme.json` define as cores (padrão: navy, lime, cyan). Pra trocar a identidade visual, edite só esse arquivo.

Feito por @willames.ia.
