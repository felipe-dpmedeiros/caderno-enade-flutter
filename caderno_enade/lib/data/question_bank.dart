import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/question.dart';

class QuestionBank {
  final String titulo;
  final String origem;
  final List<String> regras;
  final List<Question> questoes;

  const QuestionBank({
    required this.titulo,
    required this.origem,
    required this.regras,
    required this.questoes,
  });

  static Future<QuestionBank> load() async {
    final raw = await rootBundle.loadString('assets/caderno_enade.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final questoes = (data['questoes'] as List)
        .map((q) => Question.fromJson(q as Map<String, dynamic>))
        .toList();
    return QuestionBank(
      titulo: (data['titulo'] ?? 'Caderno Enade').toString(),
      origem: (data['origem'] ?? '').toString(),
      regras: ((data['regras_do_simulado'] as List?) ?? <dynamic>[])
          .map((r) => r.toString())
          .toList(),
      questoes: questoes,
    );
  }
}
