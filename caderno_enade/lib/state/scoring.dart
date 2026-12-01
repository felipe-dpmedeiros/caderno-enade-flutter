import '../models/question.dart';
import '../state/attempt_store.dart';

class QuestionResult {
  final Question question;
  final String? userAnswer;
  final Set<String> ticks;
  final String notes;
  final bool answered;
  final bool pontuavel;
  final bool correct;

  const QuestionResult({
    required this.question,
    required this.userAnswer,
    required this.ticks,
    required this.notes,
    required this.answered,
    required this.pontuavel,
    required this.correct,
  });
}

class AttemptScore {
  final List<QuestionResult> results; // ordem do sorteio
  final int pontuaveis;
  final int acertos;
  final int errados;
  final int brancos;
  final int nulos;
  final int respondidos;
  final double percent; // pode ser 0 assim que não há pontuáveis

  const AttemptScore({
    required this.results,
    required this.pontuaveis,
    required this.acertos,
    required this.errados,
    required this.brancos,
    required this.nulos,
    required this.respondidos,
    required this.percent,
  });

  String get percentLabel {
    if (pontuaveis == 0) return '—';
    final v = percent.toStringAsFixed(1).replaceAll('.', ',');
    return '$v%';
  }

  String get acertosLabel => '$acertos de $pontuaveis pontuáveis';
}

AttemptScore scoreAttempt(Attempt attempt, Map<int, Question> byId) {
  final results = <QuestionResult>[];

  for (final id in attempt.drawnIds) {
    final question = byId[id];
    if (question == null) continue; // segurança: questão não encontrada no banco
    final progress = attempt.progress[id] ?? QuestionProgress();
    final official = question.respostaCorreta;
    final answered = progress.answered;
    final pontuavel = official != null;
    final correct = pontuavel && answered && progress.answer == official;
    results.add(
      QuestionResult(
        question: question,
        userAnswer: progress.answer,
        ticks: Set<String>.of(progress.ticks),
        notes: progress.notes,
        answered: answered,
        pontuavel: pontuavel,
        correct: correct,
      ),
    );
  }

  int acertos = 0;
  int errados = 0;
  int brancos = 0;
  int nulos = 0;
  int respondidos = 0;
  int pontuaveis = 0;

  for (final r in results) {
    if (!r.pontuavel) {
      nulos++;
      continue;
    }
    pontuaveis++;
    if (r.answered) {
      respondidos++;
      if (r.correct) {
        acertos++;
      } else {
        errados++;
      }
    } else {
      brancos++;
    }
  }

  final percent = pontuaveis == 0 ? 0.0 : (acertos / pontuaveis) * 100.0;

  return AttemptScore(
    results: results,
    pontuaveis: pontuaveis,
    acertos: acertos,
    errados: errados,
    brancos: brancos,
    nulos: nulos,
    respondidos: respondidos,
    percent: percent,
  );
}
