# Política de privacidade · Texto animado

Última atualização: 7 de dezembro de 2026.

**Resumo: o plugin não coleta, não guarda e não envia seus dados. Tudo roda no seu computador.**

## O que o plugin processa

- O vídeo que você indica, o áudio extraído dele, a transcrição e os quadros gerados.
- Tudo fica em pastas do seu computador (`~/.texto-animado` e a pasta de trabalho que você escolher). Você pode apagar quando quiser.

## O que sai do seu computador

O plugin não tem servidor próprio, não pede conta, não usa chave de API e não tem telemetria. Seu vídeo, seu áudio e sua imagem nunca são enviados pelo plugin.

Para funcionar, ele baixa arquivos públicos destes serviços (o serviço vê apenas o seu endereço IP, como em qualquer download):

- Hugging Face: modelo de transcrição faster-whisper (primeira execução).
- Google Cloud Storage: modelo de recorte MediaPipe Selfie Multiclass (primeira execução, só se usar estilo "atrás").
- Google Fonts: fontes usadas no texto (a cada render).
- PyPI e npm: bibliotecas instaladas com sua autorização.

## Claude

A transcrição e os textos que você escolhe passam pela sua conversa com o Claude, como qualquer mensagem. Esse tratamento segue a política de privacidade da Anthropic: https://www.anthropic.com/legal/privacy

## Contato

Instagram [@willames.ia](https://www.instagram.com/willames.ia/) ou issues em https://github.com/WillamesVital/skill-texto-animado/issues
