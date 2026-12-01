import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../state/attempt_store.dart';
import '../state/scoring.dart';
import '../theme.dart';
import '../widgets.dart';

class AnswerCardScreen extends StatelessWidget {
  final AttemptStore store;
  final QuestionBank bank;

  const AnswerCardScreen({super.key, required this.store, required this.bank});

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
      return Scaffold(
        backgroundColor: AppColors.paper,
        appBar: AppBar(title: const Text('Cartão-resposta')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Text(
              'Nenhuma tentativa em andamento.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ),
        ),
      );
    }

    final byId = {for (final q in bank.questoes) q.id: q};
    final score = scoreAttempt(attempt, byId);

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Cartão-resposta'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
            child: Center(
              child: Text(
                '${score.respondidos}/${score.pontuaveis} respondidas',
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.sheet,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 18, 10),
                child: _CardHeader(
                  drawnCount: attempt.drawnIds.length,
                  score: score,
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final id = attempt.drawnIds[i];
                  final question = byId[id];
                  final progress = store.progressFor(id);
                  final letters = question?.letters ?? const ['A', 'B', 'C', 'D', 'E'];
                  return _AnswerRow(
                    index: i,
                    questionId: id,
                    letters: letters,
                    answer: progress.answer,
                    ticks: progress.ticks,
                    pontuavel: question?.pontuavel ?? true,
                    onToggleAnswer: (letter) => store.toggleAnswer(id, letter),
                    onToggleTick: (letter) => store.toggleTick(id, letter),
                  );
                },
                childCount: attempt.drawnIds.length,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'As marcações (✓) são independentes da resposta escolhida.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  final int drawnCount;
  final AttemptScore score;

  const _CardHeader({required this.drawnCount, required this.score});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'CARTÃO-RESPOSTA',
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 15,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.maroon,
                ),
              ),
            ),
            const Stamp(text: 'Enade', radius: 24),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Enade · simulado — folha de preenchimento',
          style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 10),
        Container(
          height: 1.4,
          color: AppColors.divider,
        ),
        const SizedBox(height: 10),
        Text(
          'Preencha a única resposta por questão. As marcações (✓) são independentes da resposta.',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 12, color: AppColors.inkFaint),
        ),
        const SizedBox(height: 6),
        Text(
          '$drawnCount questões · ${score.respondidos}/${score.pontuaveis} pontuáveis respondidas',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

class _AnswerRow extends StatelessWidget {
  final int index;
  final int questionId;
  final List<String> letters;
  final String? answer;
  final Set<String> ticks;
  final bool pontuavel;
  final ValueChanged<String> onToggleAnswer;
  final ValueChanged<String> onToggleTick;

  const _AnswerRow({
    required this.index,
    required this.questionId,
    required this.letters,
    required this.answer,
    required this.ticks,
    required this.pontuavel,
    required this.onToggleAnswer,
    required this.onToggleTick,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        color: AppColors.sheet,
        border: Border.all(color: AppColors.divider, width: 1.1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x212C271F),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.maroonDeep,
                    ),
                  ),
                  Text(
                    '#$questionId',
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 10, color: AppColors.inkFaint),
                  ),
                  if (!pontuavel)
                    Text(
                      'anulada',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 9,
                        fontStyle: FontStyle.italic,
                        color: AppColors.inkFaint,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: letters.map((letter) {
                  final selected = answer == letter;
                  final ticked = ticks.contains(letter);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onToggleAnswer(letter),
                      child: Column(
                        children: [
                          Text(
                            letter,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: selected ? AppColors.maroon : AppColors.inkFaint,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? AppColors.maroon : AppColors.inkFaint,
                                width: 1.6,
                              ),
                              gradient: selected
                                  ? const RadialGradient(
                                      colors: [AppColors.maroon, AppColors.maroonDeep],
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(Icons.check, size: 16, color: AppColors.sheet)
                                : null,
                          ),
                          const SizedBox(height: 2),
                          GestureDetector(
                            onTap: () => onToggleTick(letter),
                            child: Container(
                              width: 22,
                              height: 20,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: ticked ? AppColors.sage : AppColors.divider,
                                  width: 1.1,
                                ),
                                color: ticked ? AppColors.sage.withValues(alpha: 0.18) : AppColors.sheet,
                              ),
                              child: Text(
                                ticked ? '✓' : '',
                                style: const TextStyle(
                                  fontFamily: 'Lora',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.sage,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
