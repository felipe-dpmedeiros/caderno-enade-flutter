# Caderno Enade — projeto Flutter

App Android para simulado de provas (10 questões por tentativa, cartão-resposta, rascunho por questão, nota e histórico de desempenho).

A documentação completa — instalação, build, capturas de tela e referências — está no [README do repositório raiz](../README.md).

## Comercial

Trailer animado de 30 s (1920×1080 @ 60 fps, Remotion) — commitado em `comercial/out/Commercial.mp4`.

- Veja o vídeo e as cenas no [README raiz](../README.md#comercial)
- Detalhes e como rodar o Remotion em [`comercial/README.md`](comercial/README.md)

## Build

```bash
flutter analyze
flutter test

cd android
gradlew assembleRelease   # requer JAVA_HOME → JDK 21 no ambiente atual
```

## Dados

- Banco de questões: `assets/caderno_enade.json` (45 questões · 42 temas · 2 anuladas)
- Persistência: `shared_preferences` — `caderno_enade_attempt_v1` (tentativa corrente) e `caderno_enade_history_v1` (histórico finalizado)
- Fontes: `assets/fonts/Lora.ttf` (tipografia embutida)
