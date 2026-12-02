# Comercial do Caderno Enade

Trailer animado de **30 s** (1920×1080 @ 60 fps) para promover o Caderno Enade — construído com **Remotion** (React para vídeo), no tema visual do app (papel creme, bordô, dourado), sem voz, com a trilha de fundo como única música.

<video controls playsinline title="Comercial do Caderno Enade" src="https://raw.githubusercontent.com/felipe-dpmedeiros/caderno-enade-flutter/main/caderno_enade/comercial/out/Commercial.mp4" style="width:100%;border-radius:10px"></video>

[Assistir / baixar o comercial (raw)](https://github.com/felipe-dpmedeiros/caderno-enade-flutter/raw/main/caderno_enade/comercial/out/Commercial.mp4)

> O vídeo pronto está em `out/Commercial.mp4` (commitado neste repositório).

## O que tem no vídeo

Cortes de cena sincronizados à batida da trilha (~122 BPM), com motion graphics:

1. **Hook** — "Modelos de fronteira de meses atrás, agora na sua máquina"
2. **Produto** — Caderno Enade (Flutter multiplataforma) com screenshot do app
3. **Detalhe** — features (cartão-resposta, rascunho, histórico) com GIF animado
4. **Selos** — "Inkling 2 Mini · RTX 5060 Ti 16 GB" + "26B parâmetros · ~3 bits"
5. **Créditos** — Thinking Machines + ISTA-DASLab (GSQ-RCO GGUF)
6. **Final** — "Este vídeo foi feito pelo próprio Inkling."

## Estrutura

```
src/
  Composition.tsx     composição principal (Commercial, 1800 frames @ 60 fps)
  shared.tsx          tema, paleta, motion helpers, beat-sync
  scenes/             6 cenas (Hook → Final)
  Root.tsx            registro da composição
  index.ts            entry + font loading (Lora)
public/
  *.png, flow.gif     screenshots do app e GIF animado
  Lora.ttf            tipografia embutida
  thinking-machines-logo.png, ista-daslab-logo.webp
  music.mp3           trilha (IGNORADA — não commitada)
out/
  Commercial.mp4      resultado final (commitado)
```

## Como rodar

```bash
npm install

# Preview interativo
npm run dev        # Remotion Studio (opcional)

# Render do vídeo
npx remotion render Commercial out/Commercial.mp4
```

O vídeo é renderizado com headless Chrome instalado pelo Remotion.

## Assets e fontes

- **Tipografia**: Lora (TTF embutida em `public/Lora.ttf`).
- **Screenshots do app**: copiados de `docs/assets/` do repositório raiz.
- **Trilha de fundo**: Mixkit ("Mountains") — não incluída no repositório (não commitada, ver `.gitignore`).
- **Logos**: Thinking Machines e ISTA-DASLab (`public/`).

## Notas

- Nenhuma voz ou narração — só música + texto on-screen em PT-BR.
- O `out/` é usado apenas para o vídeo final commitado; demais artefatos de render são ignorados.
- A música não é commitada (ver `.gitignore`).
