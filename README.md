# Texto animado

Plugin pro Claude Code que coloca **texto animado no seu vídeo vertical** (Reels, TikTok, Shorts).

Você manda o vídeo. O Claude transcreve a fala, mostra uma galeria com os 20 estilos aplicados no seu próprio vídeo, você escolhe e recebe o MP4 pronto.

## Instalar

No Claude Code:

```
/plugin marketplace add WillamesVital/skill-texto-animado
/plugin install texto-animado@willames-ia
```

Depois é só pedir: "coloca texto animado nesse vídeo".

Na primeira vez a skill monta o motor em `~/.texto-animado` e pede pra instalar as bibliotecas. Precisa ter no computador: [ffmpeg](https://ffmpeg.org/download.html), [Node.js 18+](https://nodejs.org) e [Python 3.10+](https://www.python.org/downloads/).

## Os 20 estilos

| Impacto | Elegante | Explicar | Da marca |
|---|---|---|---|
| 1 Palavra gigante | 6 Manuscrita | 11 Seta com nota | 16 Terminal |
| 2 Texto atrás | 7 Citação | 12 Etiqueta | 17 Marca-texto |
| 3 Texto vazado | 8 Texto em arco | 13 Card | 18 Contador |
| 4 Número atrás | 9 Texto de vidro | 14 Título no topo | 19 Tag |
| 5 Manchete correndo | 10 Intertítulo | 15 Carimbo | 20 Legenda palavra por palavra |

"Texto atrás" e "Número atrás" recortam você do fundo, quadro a quadro, e colocam o texto entre você e a parede.

## Como funciona

1. Transcrição com tempo de cada palavra (faster-whisper).
2. Galeria dos 20 estilos num quadro do seu vídeo.
3. Você escolhe: um estilo só, vários, ou deixa o Claude escolher.
4. Recorte da pessoa (MediaPipe), só se usar estilo "atrás".
5. Camadas de texto (Playwright) e montagem final (ffmpeg).

O código do motor fica em Markdown, em `skills/texto-animado/engine/`, e o Claude monta os arquivos no seu computador na primeira vez.

Tudo roda no seu computador, sem API paga.

## Suas cores

Edite `~/.texto-animado/theme.json` depois da primeira execução. O padrão é a paleta do @willames.ia (navy, lime, cyan).

## Créditos

Feito por [@willames.ia](https://www.instagram.com/willames.ia/). Licença MIT. [Privacidade](PRIVACY.md).
Fontes do Google Fonts (carregadas na hora do render): Bricolage Grotesque, DM Sans, DM Mono, Caveat e Instrument Serif.
Recorte: modelo Selfie Multiclass do MediaPipe (Google), baixado na primeira execução.
