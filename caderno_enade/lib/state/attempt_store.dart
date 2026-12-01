import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuestionProgress {
  String? answer;
  Set<String> ticks;
  String notes;

  QuestionProgress({this.answer, Set<String>? ticks, this.notes = ''})
      : ticks = ticks ?? <String>{};

  Map<String, dynamic> toJson() => {
        'answer': answer,
        'ticks': ticks.toList(),
        'notes': notes,
      };

  factory QuestionProgress.fromJson(Map<String, dynamic> json) {
    return QuestionProgress(
      answer: json['answer']?.toString(),
      ticks: ((json['ticks'] as List?) ?? <dynamic>[])
          .map((t) => t.toString())
          .toSet(),
      notes: (json['notes'] ?? '').toString(),
    );
  }

  bool get answered => answer != null && answer!.isNotEmpty;
}

class Attempt {
  final List<int> drawnIds;
  final Map<int, QuestionProgress> progress;
  bool finished;
  DateTime? finishedAt;

  Attempt({
    required this.drawnIds,
    Map<int, QuestionProgress>? progress,
    this.finished = false,
    this.finishedAt,
  }) : progress = progress ?? <int, QuestionProgress>{};

  Map<String, dynamic> toJson() => {
        'drawnIds': drawnIds,
        'finished': finished,
        'finishedAt': finishedAt?.toIso8601String(),
        'progress': progress.map(
          (id, p) => MapEntry(id.toString(), p.toJson()),
        ),
      };

  factory Attempt.fromJson(Map<String, dynamic> json) {
    final progress = <int, QuestionProgress>{};
    final rawProgress = json['progress'] as Map<String, dynamic>? ?? {};
    rawProgress.forEach((key, value) {
      final id = int.tryParse(key);
      if (id != null && value is Map<String, dynamic>) {
        progress[id] = QuestionProgress.fromJson(value);
      }
    });
    return Attempt(
      drawnIds: ((json['drawnIds'] as List?) ?? <dynamic>[])
          .map((id) => (id as num).toInt())
          .toList(),
      progress: progress,
      finished: (json['finished'] ?? false) == true,
      finishedAt: json['finishedAt'] == null
          ? null
          : DateTime.tryParse(json['finishedAt'].toString()),
    );
  }
}

/// Persisted state of a single exam attempt.
class AttemptStore extends ChangeNotifier {
  static const String _key = 'caderno_enade_attempt_v1';

  Attempt? current;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      current = null;
      notifyListeners();
      return;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final attempt = Attempt.fromJson(decoded);
      current = attempt.drawnIds.isEmpty ? null : attempt;
    } catch (e) {
      current = null;
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    if (current == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, jsonEncode(current!.toJson()));
    }
  }

  QuestionProgress progressFor(int questionId) {
    final attempt = current;
    if (attempt == null) return QuestionProgress();
    return attempt.progress.putIfAbsent(questionId, () => QuestionProgress());
  }

  Future<void> toggleAnswer(int questionId, String letter) async {
    final progress = progressFor(questionId);
    progress.answer = progress.answer == letter ? null : letter;
    await _persist();
    notifyListeners();
  }

  Future<void> toggleTick(int questionId, String letter) async {
    final progress = progressFor(questionId);
    final next = Set<String>.of(progress.ticks);
    if (next.contains(letter)) {
      next.remove(letter);
    } else {
      next.add(letter);
    }
    progress.ticks = next;
    await _persist();
    notifyListeners();
  }

  Future<void> setNotes(int questionId, String notes) async {
    final progress = progressFor(questionId);
    progress.notes = notes;
    await _persist();
    notifyListeners();
  }

  Future<void> startNewAttempt(List<int> allIds, {int count = 10}) async {
    final shuffled = List<int>.of(allIds)..shuffle(Random());
    final drawn = shuffled.take(count).toList();
    current = Attempt(drawnIds: drawn, progress: {});
    for (final id in drawn) {
      current!.progress[id] = QuestionProgress();
    }
    await _persist();
    notifyListeners();
  }

  Future<void> markFinished() async {
    final attempt = current;
    if (attempt == null) return;
    attempt.finished = true;
    attempt.finishedAt = DateTime.now();
    await _persist();
    notifyListeners();
  }

  Future<void> clearAttempt() async {
    current = null;
    await _persist();
    notifyListeners();
  }
}
