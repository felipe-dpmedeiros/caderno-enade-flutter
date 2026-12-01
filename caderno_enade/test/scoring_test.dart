import 'package:flutter_test/flutter_test.dart';

import 'package:caderno_enade/models/question.dart';
import 'package:caderno_enade/state/attempt_store.dart';
import 'package:caderno_enade/state/scoring.dart';

Question _q({
  required int id,
  String? answer,
  List<String> letters = const ['A', 'B', 'C', 'D', 'E'],
}) {
  final alternativas = {for (final l in letters) l: 'texto $l'};
  return Question(
    id: id,
    tema: 'tema $id',
    contexto: '',
    enunciado: 'en $id',
    apoio: '',
    alternativas: alternativas,
    respostaCorreta: answer,
    resolucao: 'resolução $id',
    referencias: const [],
  );
}

void main() {
  test('nota calcula acertos sobre pontuáveis e ignora anuladas', () {
    // 3 questões pontuáveis + 1 anulada
    final byId = {
      1: _q(id: 1, answer: 'B'),
      2: _q(id: 2, answer: 'C'),
      3: _q(id: 3, answer: 'D'),
      4: _q(id: 4, answer: null),
    };
    final attempt = Attempt(
      drawnIds: [1, 2, 3, 4],
      progress: {
        1: QuestionProgress(answer: 'B', ticks: {'A'}, notes: 'rascunho'),
        2: QuestionProgress(answer: 'A'),
        3: QuestionProgress(), // branco
        4: QuestionProgress(answer: 'A'), // anulada, fora do cálculo
      },
    );

    final score = scoreAttempt(attempt, byId);

    expect(score.pontuaveis, 3);
    expect(score.acertos, 1);
    expect(score.errados, 1);
    expect(score.brancos, 1);
    expect(score.nulos, 1);
    expect(score.respondidos, 2);
    expect(score.percent, (1 / 3) * 100);
    expect(score.percentLabel, '33,3%');
  });

  test('ticks independentes e rascunho são conservados', () {
    final byId = {
      1: _q(id: 1, answer: 'A'),
    };
    final attempt = Attempt(
      drawnIds: [1],
      progress: {
        1: QuestionProgress(answer: 'A', ticks: {'A', 'C'}, notes: 'nota única'),
      },
    );

    final score = scoreAttempt(attempt, byId);
    expect(score.results.first.ticks, {'A', 'C'});
    expect(score.results.first.notes, 'nota única');
    expect(score.results.first.correct, isTrue);
  });

  test('persistência round-trip', () {
    final attempt = Attempt(
      drawnIds: [1, 2],
      progress: {
        1: QuestionProgress(answer: 'A', ticks: {'B'}, notes: 'anotado'),
        2: QuestionProgress(),
      },
      finished: true,
      finishedAt: DateTime.now(),
    );
    final json = attempt.toJson();
    final restored = Attempt.fromJson(json);
    expect(restored.drawnIds, [1, 2]);
    expect(restored.finished, isTrue);
    expect(restored.progress[1]?.answer, 'A');
    expect(restored.progress[1]?.ticks, {'B'});
    expect(restored.progress[1]?.notes, 'anotado');
    expect(restored.finishedAt, isNotNull);
  });
}
