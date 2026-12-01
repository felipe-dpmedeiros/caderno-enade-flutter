class QuestionReference {
  final String titulo;
  final String url;

  const QuestionReference({required this.titulo, required this.url});

  factory QuestionReference.fromJson(Map<String, dynamic> json) =>
      QuestionReference(
        titulo: (json['titulo'] ?? '').toString(),
        url: (json['url'] ?? '').toString(),
      );
}

class Question {
  final int id;
  final String tema;
  final String contexto;
  final String enunciado;
  final String apoio;
  final Map<String, String> alternativas;
  final String? respostaCorreta;
  final String resolucao;
  final List<QuestionReference> referencias;

  const Question({
    required this.id,
    required this.tema,
    required this.contexto,
    required this.enunciado,
    required this.apoio,
    required this.alternativas,
    required this.respostaCorreta,
    required this.resolucao,
    required this.referencias,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final altJson = (json['alternativas'] as Map<String, dynamic>?) ?? {};
    final alt = <String, String>{};
    final keys = altJson.keys.toList()..sort();
    for (final key in keys) {
      alt[key] = (altJson[key] ?? '').toString();
    }
    final refs = (json['referencias'] as List?) ?? <dynamic>[];
    return Question(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tema: (json['tema'] ?? '').toString(),
      contexto: (json['contexto'] ?? '').toString(),
      enunciado: (json['enunciado'] ?? '').toString(),
      apoio: (json['apoio'] ?? '').toString(),
      alternativas: alt,
      respostaCorreta: json['resposta_correta']?.toString(),
      resolucao: (json['resolucao'] ?? '').toString(),
      referencias: refs
          .map((r) => QuestionReference.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  }

  List<String> get letters => alternativas.keys.toList();
  bool get pontuavel => respostaCorreta != null;
}
