# Caderno Enade

Simulado de provas com estética de caderno de prova: sorteio de 10 questões, cartão-resposta, marcações e rascunho independentes, notas e resolução por questão, e histórico de desempenho com gráfico de evolução.

**Neste repositório, dois projetos:**

- **App Flutter (Android)** — o simulado de provas, em [`caderno_enade/`](caderno_enade): 45 questões em 42 temas, cartão-resposta, rascunho por questão, nota e histórico. Detalhes abaixo.
- **Comercial** — trailer animado de 30 s com **Remotion** (`caderno_enade/comercial/`). Veja o vídeo e os detalhes no [README do comercial](caderno_enade/comercial/README.md).

![Caderno Enade](docs/assets/images/hero.png)

## Comercial

Trailer animado de **30 s** (1920×1080 @ 60 fps) promovendo o Caderno Enade, construído com **Remotion** (React para vídeo) — cortes de cena sincronizados à batida da trilha de fundo (~122 BPM), motion graphics fortes e a paleta do app (papel creme, bordõ, dourado). Sem voz: só música e texto on-screen, em português.

<video controls playsinline title="Comercial do Caderno Enade" src="https://raw.githubusercontent.com/felipe-dpmedeiros/caderno-enade-flutter/main/caderno_enade/comercial/out/Commercial.mp4" style="width:100%;border-radius:10px"></video>

[Assistir / baixar o comercial (raw)](https://github.com/felipe-dpmedeiros/caderno-enade-flutter/raw/main/caderno_enade/comercial/out/Commercial.mp4)

O vídeo tem 6 cenas:

1. **Hook** — "Modelos de fronteira de meses atrás, agora na sua máquina"
2. **Produto** — Caderno Enade (Flutter multiplataforma) + screenshot do app
3. **Detalhe** — cartão-resposta, rascunho, histórico + GIF animado
4. **Selos** — "Inkling 2 Mini · RTX 5060 Ti 16 GB" + "26B parâmetros · ~3 bits"
5. **Créditos** — Thinking Machines + ISTA-DASLab (GSQ-RCO GGUF)
6. **Final** — "Este vídeo foi feito pelo próprio Inkling."

O código do comercial vive em [`caderno_enade/comercial/`](caderno_enade/comercial) — ver o [README do comercial](caderno_enade/comercial/README.md).

## O que é

O **Caderno Enade** é um aplicativo Flutter (Android) que transforma um banco de 45 questões de sistemas de informação num simulado realista — com a cara de um caderno de provas de terno: papel creme, faixa bordô, linha margem e acentos dourados/sage.

- **Caderno visual**: fonte serif (Lora) encapsulada, papel creme, borda bordô, linha de margem vermelha na folha.
- **Sorteio**: 10 questões distintas a partir do banco de 45.
- **Cartão-resposta**: marcações (✓) independentes das respostas escolhidas, com uma folha de respostas impressa.
- **Rascunho por questão**: anotações livres arquivadas por questão, salvo automaticamente.
- **Nota e resolução**: ao finalizar, a nota em percentual e, em revisão, cada questão com resposta correta, resolução comentada e fontes embutidas.
- **Histórico de desempenho**: gráfico de evolução da nota (T1…Tn), média, melhor nota e um card de recomendação de temas a reforçar.

## Como rodar

Requisitos: Android SDK + JDK 17/21, NDK e um emulador ou dispositivo Android.

```bash
cd caderno_enade
flutter analyze
flutter test

# build de release (o Gradle 8.x requer JBR/JDK 21 neste ambiente)
cd android
gradlew assembleRelease          # com JAVA_HOME apontando para JDK 21
```

Instale no dispositivo conectado (emulador `emulator-5580` no ambiente de referência):

```bash
adb -s emulator-5580 install -r build/app/outputs/flutter-apk/app-release.apk
```

Os dados ficam salvos apenas no aparelho (SharedPreferences): `caderno_enade_attempt_v1` para o progresso do exame corrente e `caderno_enade_history_v1` para o histórico de tentativas finalizadas.

## Idioma e regras do simulado

Fonte do material: `caderno_enade/assets/caderno_enade.json` — título “Caderno Enade”, 45 questões em 42 temas, com contexto, enunciado, apoio quando houver, alternativas A a E, resolução comentada e referências.

- **Pontuáveis**: questões com `resposta_correta` definida. As anuladas (`resposta_correta: null`, hoje **#2** e **#34**) saem do denominador e aparecem na revisão com o comentário.
- **Notas**: acertos ÷ pontuáveis × 100. Pontuáveis em branco permanecem no denominador.
- **Marcações**: independentes da resposta escolhida; são usadas somente no cartão-resposta.

## Telas

![Fluxo](docs/assets/gifs/flow.gif)

| Tela | O que mostra |
| --- | --- |
| Home | Carta de identificação (selo ENADE), situação da tentativa corrente, histórico e regras do simulado |
| Exame | Folha com contexto emoldurado em dourado, enunciado em destaque, alternativas A–E com letra, círculo e marcação independente, rascunho e barra inferior (“Cartão-resposta” / “Finalizar prova”) |
| Cartão-resposta | Folha de marcações estilo formulário, com 10/10 pontuáveis |
| Resultado | Selo “NOTA”, percentual grande, chips de acertos/erros/brancos/anuladas, nota e mini-histórico |
| Histórico | Estatísticas de tentativas (2 / 90,0% / 100,0%), gráfico de evolução da nota com linhas de grade, card de temas a reforçar e lista de tentativas |

## Projeção de conteúdo

- **Home** — `lib/screens/home_screen.dart`
- **Exame** — `lib/screens/exam_screen.dart`
- **Cartão-resposta** — `lib/screens/answer_card_screen.dart`
- **Resultado** — `lib/screens/results_screen.dart`
- **Histórico** — `lib/screens/history_screen.dart`
- **Estado / persistência** — `lib/state/attempt_store.dart`, `lib/state/history_store.dart`, `lib/state/scoring.dart`
- **Banco de questões** — `lib/data/question_bank.dart` + `lib/models/question.dart`
- **Estética** — `lib/theme.dart`, `lib/widgets.dart`
- **Testes** — `test/scoring_test.dart`

## Banco de dados

`caderno_enade/assets/caderno_enade.json` contém 45 questões em 42 temas. `caderno-enade-referencia.txt` é o arquivo de referência bruto original que alimentou o banco (cada questão traz contexto, enunciado, apoio, alternativas, resolução e referências apontando para as provas de origem — Enade 2014, 2017 e QSTDs de documentação complementar).

Ajuste de contagem: 43 questões pontuáveis (45 − 2 anuladas).

## Referências e fontes

- Material de origem: banco de questões com resoluções comentadas e fontes — `caderno-enade-referencia.txt` (referência bruto).
- Cada questão carrega `resolucao` (comentário pedagógico) e `referencias[]` (títulos e URLs de provas ou documentação) — algumas ligadas diretamente pela tela de revisão via `url_launcher`.
- Provas de origem consultadas nos dados: **Enade 2014** e **Enade 2017** (Sistemas de Informação), gabaritos do caderno, e documentação complementar (NIST — riscos de IA, LIFO, primeiro quartil, DORA, PostgreSQL, NetworkX, etc.).
- Tecnologias usadas: **Flutter / Dart**, **Material 3**, **SharedPreferences**, **url_launcher**, fonte **Lora** (TTF embutida) e **Java 21/Gradle 8.12** para o build.

## Testes

```bash
cd caderno_enade
flutter test    # 3 testes — nota calculada sobre pontuáveis, ticks/rascunho preservados, persistência round-trip
```

## Estrutura do repositório

```
README.md
docs/assets/
  images/    hero.png, home.png, exam.png, carta.png, results.png, history.png
  gifs/      flow.gif
caderno-enade-referencia.txt   referência bruto (45 questões)
caderno_enade/                projeto Flutter (app)
  assets/caderno_enade.json    banco de 45 questões
  assets/fonts/Lora.ttf        tipografia
  lib/                         fonte Dart
  test/                        testes de scoring
  android/                     build de release
  comercial/                   projeto Remotion (comercial de 30 s)
    src/                       composição + 6 cenas
    public/                    screenshots, logos, fonte Lora
    out/Commercial.mp4         vídeo final (commitado)
```

## Convenções de dados

- `id`: número da questão no material de origem.
- `tema`: 1 de 42 temas.
- `contexto`: texto de apoio entre aspas — opcional.
- `apoio`: nota/notação extra do caderno — opcional.
- `alternativas`: A–E.
- `resposta_correta`: A–E ou `null` (anulada).
- `resolucao`: resolução comentada com a fonte da questão.
- `referencias`: lista de `{titulo, url}` para a aba de resolução.
