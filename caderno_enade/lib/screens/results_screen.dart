import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/question_bank.dart';
import '../models/question.dart';
import '../state/attempt_store.dart';
import '../state/scoring.dart';
import '../theme.dart';
import '../widgets.dart';

class ResultsScreen extends StatelessWidget {
  final AttemptStore store;
  final QuestionBank bank;

  const ResultsScreen({super.key, required this.store, required this.bank});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final attempt = store.current;
    if (attempt == null) {
      return const SizedBox.shrink();
    }
    final byId = {for (final q in bank.questoes) q.id: q};
    final score = scoreAttempt(attempt, byId);

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Nota e resoluções'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _ScoreHeader(score: score, finishedAt: attempt.finishedAt),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _ReviewCard(index: i, result: score.results[i]),
                  childCount: score.results.length,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.sheet,
          border: Border(top: BorderSide(color: AppColors.divider, width: 1.2)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('Voltar à capa'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  await store.startNewAttempt(bank.questoes.map((q) => q.id).toList());
                  if (!context.mounted) return;
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Nova tentativa'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreHeader extends StatelessWidget {
  final AttemptScore score;
  final DateTime? finishedAt;

  const _ScoreHeader({required this.score, required this.finishedAt});

  @override
  Widget build(BuildContext context) {
    final passed = score.percent >= 50;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.maroonDeep,
        border: Border(bottom: BorderSide(color: AppColors.gold, width: 4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stamp(text: 'Nota', radius: 36),
          const SizedBox(height: 6),
          Text(
            score.percentLabel,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 52,
              fontWeight: FontWeight.w800,
              color: AppColors.sheet,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            passed ? 'Prova concluída' : 'Tentativa em análise',
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 14,
              color: AppColors.gold,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              _StatChip('Acertos', '${score.acertos}', AppColors.sage),
              _StatChip('Errados', '${score.errados}', AppColors.ruby),
              _StatChip('Brancos', '${score.brancos}', AppColors.inkFaint),
              _StatChip('Anuladas', '${score.nulos}', AppColors.gold),
              _StatChip('Respondidas', '${score.respondidos}', AppColors.teal),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            score.acertosLabel +
                (score.pontuaveis > 0
                    ? ' · equivale a ${score.acertos}/${score.pontuaveis} no denominador'
                    : ''),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 11.5,
              color: AppColors.sheet,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: Color(0x22FFFFFF),
        border: Border.all(color: Color(0x33FFFFFF), width: 1),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.sheet,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 10,
              letterSpacing: 1.2,
              color: AppColors.gold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final int index;
  final QuestionResult result;

  const _ReviewCard({required this.index, required this.result});

  @override
  Widget build(BuildContext context) {
    final question = result.question;
    final official = question.respostaCorreta;
    final statusColor = !result.pontuavel
        ? AppColors.gold
        : result.correct
            ? AppColors.sage
            : result.answered
                ? AppColors.ruby
                : AppColors.inkFaint;
    final statusLabel = !result.pontuavel
        ? 'Anulada'
        : result.correct
            ? 'Correta'
            : result.answered
                ? 'Incorreta'
                : 'Em branco';

    return Sheet(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '${index + 1}',
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.maroonDeep,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Questão ${question.id} · ${question.tema}',
                style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700, fontSize: 12),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: statusColor.withValues(alpha: 0.12),
                  border: Border.all(color: statusColor, width: 1.2),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _answerLine(result, official),
          const SizedBox(height: 6),
          Text(
            question.resolucao,
            style: AppTextStyles.body.copyWith(
              fontSize: 13.5,
              height: 1.55,
              color: AppColors.inkSoft,
            ),
          ),
          if (result.ticks.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Tiques: ${result.ticks.toList()..sort()}',
              style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
          if (result.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            DashedBox(
              color: AppColors.divider,
              background: AppColors.paper.withValues(alpha: 0.6),
              padding: const EdgeInsets.all(10),
              child: Text(
                result.notes.trim(),
                style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic, fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 8),
          const SectionLabel('Fontes'),
          if (question.referencias.isEmpty)
            Text(
              'Nenhuma fonte disponível no material.',
              style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic),
            )
          else
            ...question.referencias.map((ref) => _sourceRow(ref)),
        ],
      ),
    );
  }

  Widget _answerLine(QuestionResult result, String? official) {
    if (!result.pontuavel) {
      return Text(
        'Resposta anulada pelo material · não computada na nota.',
        style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic, color: AppColors.inkSoft),
      );
    }
    final user = result.userAnswer ?? '—';
    final correct = official ?? '?';
    final userLabel = result.answered ? 'Sua resposta: $user' : 'Sua resposta: em branco';
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        Text(
          userLabel,
          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700),
        ),
        Icon(
          Icons.arrow_forward,
          size: 14,
          color: AppColors.inkFaint,
        ),
        Text(
          'Correta: $correct',
          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700, color: AppColors.sage),
        ),
      ],
    );
  }

  Widget _sourceRow(QuestionReference ref) {
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: () => launchUrl(Uri.parse(ref.url.toString()), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.link, size: 15, color: AppColors.teal),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                ref.titulo,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
            Icon(Icons.open_in_new, size: 13, color: AppColors.inkFaint),
          ],
        ),
      ),
    );
  }
}
