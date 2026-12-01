import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/attempt_store.dart';
import '../state/scoring.dart';

class TemaStat {
  int total;
  int correct;

  TemaStat({this.total = 0, this.correct = 0});

  double get accuracy => total == 0 ? 0.0 : correct / total;

  Map<String, dynamic> toJson() => {'total': total, 'correct': correct};

  factory TemaStat.fromJson(Map<String, dynamic> json) {
    return TemaStat(
      total: (json['total'] as num?)?.toInt() ?? 0,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
    );
  }
}

class HistoryRecord {
  final String id;
  final DateTime finishedAt;
  final double percent;
  final int pontuaveis;
  final int acertos;
  final int errados;
  final int brancos;
  final int nulos;
  final int respondidos;
  final Map<String, TemaStat> themes;

  HistoryRecord({
    required this.id,
    required this.finishedAt,
    required this.percent,
    required this.pontuaveis,
    required this.acertos,
    required this.errados,
    required this.brancos,
    required this.nulos,
    required this.respondidos,
    required this.themes,
  });

  String get percentLabel {
    if (pontuaveis == 0) return '—';
    return '${percent.toStringAsFixed(1).replaceAll('.', ',')}%';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'finishedAt': finishedAt.toIso8601String(),
        'percent': percent,
        'pontuaveis': pontuaveis,
        'acertos': acertos,
        'errados': errados,
        'brancos': brancos,
        'nulos': nulos,
        'respondidos': respondidos,
        'themes': themes.map((k, v) => MapEntry(k, v.toJson())),
      };

  factory HistoryRecord.fromJson(Map<String, dynamic> json) {
    final themes = <String, TemaStat>{};
    final rawThemes = json['themes'] as Map<String, dynamic>? ?? {};
    rawThemes.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        themes[key] = TemaStat.fromJson(value);
      }
    });
    return HistoryRecord(
      id: (json['id'] as String?) ?? '${json['finishedAt']}',
      finishedAt: DateTime.tryParse(json['finishedAt']?.toString() ?? '') ?? DateTime.now(),
      percent: (json['percent'] as num?)?.toDouble() ?? 0.0,
      pontuaveis: (json['pontuaveis'] as num?)?.toInt() ?? 0,
      acertos: (json['acertos'] as num?)?.toInt() ?? 0,
      errados: (json['errados'] as num?)?.toInt() ?? 0,
      brancos: (json['brancos'] as num?)?.toInt() ?? 0,
      nulos: (json['nulos'] as num?)?.toInt() ?? 0,
      respondidos: (json['respondidos'] as num?)?.toInt() ?? 0,
      themes: themes,
    );
  }

  factory HistoryRecord.fromAttempt(
    AttemptScore score,
    Attempt attempt,
    DateTime finishedAt,
  ) {
    final themes = <String, TemaStat>{};
    for (final r in score.results) {
      if (!r.pontuavel) continue;
      final stat = themes.putIfAbsent(r.question.tema, () => TemaStat());
      stat.total += 1;
      if (r.correct) stat.correct += 1;
    }
    return HistoryRecord(
      id: '${finishedAt.microsecondsSinceEpoch}_${attempt.drawnIds.length}',
      finishedAt: finishedAt,
      percent: score.percent,
      pontuaveis: score.pontuaveis,
      acertos: score.acertos,
      errados: score.errados,
      brancos: score.brancos,
      nulos: score.nulos,
      respondidos: score.respondidos,
      themes: themes,
    );
  }
}

class TemaResumo {
  final String tema;
  final int total;
  final int correct;
  final double accuracy;

  const TemaResumo({
    required this.tema,
    required this.total,
    required this.correct,
    required this.accuracy,
  });

  String get percentLabel => '${(accuracy * 100).toStringAsFixed(0)}%';
}

class HistoryStore extends ChangeNotifier {
  static const String _key = 'caderno_enade_history_v1';

  List<HistoryRecord> records = [];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      records = [];
      notifyListeners();
      return;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final rawList = decoded['records'] as List? ?? [];
      records = rawList
          .map((r) => HistoryRecord.fromJson(r as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.finishedAt.compareTo(b.finishedAt));
    } catch (_) {
      records = [];
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'records': records.map((r) => r.toJson()).toList(),
      }),
    );
  }

  Future<void> add(HistoryRecord record) async {
    // evita duplicar o mesmo registro
    if (records.any((r) => r.id == record.id)) return;
    records = [...records, record];
    await _persist();
    notifyListeners();
  }

  Future<void> clear() async {
    records = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    notifyListeners();
  }

  /// Agrupa acertos por tema em todas as tentativas finalizadas.
  List<TemaResumo> temaAggregate() {
    final agg = <String, TemaStat>{};
    for (final record in records) {
      for (final entry in record.themes.entries) {
        final cur = agg.putIfAbsent(entry.key, () => TemaStat());
        cur.total += entry.value.total;
        cur.correct += entry.value.correct;
      }
    }
    final out = agg.entries
        .map((e) => TemaResumo(
              tema: e.key,
              total: e.value.total,
              correct: e.value.correct,
              accuracy: e.value.accuracy,
            ))
        .toList()
      ..sort((a, b) {
        final cmp = a.accuracy.compareTo(b.accuracy);
        if (cmp != 0) return cmp;
        return b.total.compareTo(a.total);
      });
    return out;
  }

  /// Temas mais fracos (menor % de acertos), com amostras mínimas e abaixo do limite de 80%.
  List<TemaResumo> weakThemes({int minTotal = 2, int take = 3, double threshold = 0.8}) {
    return temaAggregate().where((t) => t.total >= minTotal && t.accuracy < threshold).take(take).toList();
  }

  /// Resumo final da história para a frase de recomendação.
  List<TemaResumo> recommendationThemes() {
    final weak = weakThemes();
    if (weak.isNotEmpty) return weak;
    // sem amostra suficiente para o limite mínimo: recomenda os temas abaixo de 100%
    final below100 = temaAggregate().where((t) => t.accuracy < 1.0).toList();
    return below100;
  }

  double get meanPercent => records.isEmpty
      ? 0.0
      : records.map((r) => r.percent).reduce((a, b) => a + b) / records.length;

  double get bestPercent => records.isEmpty
      ? 0.0
      : records.map((r) => r.percent).reduce((a, b) => a > b ? a : b);
}

