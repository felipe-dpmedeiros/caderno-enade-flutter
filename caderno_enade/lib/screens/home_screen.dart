import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../screens/answer_card_screen.dart';
import '../screens/exam_screen.dart';
import '../screens/history_screen.dart';
import '../screens/results_screen.dart';
import '../state/attempt_store.dart';
import '../state/history_store.dart';
import '../state/scoring.dart';
import '../theme.dart';
import '../widgets.dart';

class HomeScreen extends StatefulWidget {
  final AttemptStore store;
  final QuestionBank bank;
  final HistoryStore history;

  const HomeScreen({
    super.key,
    required this.store,
    required this.bank,
    required this.history,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final bank = widget.bank;
    final attempt = widget.store.current;
    final drawn = attempt?.drawnIds.length ?? 0;
    final progress = attempt == null
        ? 0
        : attempt.progress.values.where((p) => p.answered).length;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.maroon,
              foregroundColor: AppColors.sheet,
              elevation: 0,
              title: Text(
                'Caderno Enade',
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.sheet,
                ),
              ),
              actions: [
                if (attempt != null)
                  IconButton(
                    tooltip: 'Cartão-resposta',
                    icon: const Icon(Icons.grid_view_rounded, size: 22),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AnswerCardScreen(store: widget.store, bank: bank),
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: 'Histórico',
                  icon: const Icon(Icons.history, size: 22),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HistoryScreen(history: widget.history, store: widget.store),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Cover(
                      count: bank.questoes.length,
                    ),
                    const SizedBox(height: 16),
                    _statusCard(attempt, progress, drawn),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () async {
                        await widget.store.startNewAttempt(
                          bank.questoes.map((q) => q.id).toList(),
                        );
                        if (!context.mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExamScreen(
                              store: widget.store,
                              bank: bank,
                              history: widget.history,
                            ),
                          ),
                        );
                      },
                      child: const Text('Nova tentativa'),
                    ),
                    const SizedBox(height: 22),
                    const SectionLabel('Regras do simulado'),
                    ...bank.regras.map((r) => _ruleRow(r)),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HistoryScreen(
                            history: widget.history,
                            store: widget.store,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.bar_chart, size: 18),
                      label: const Text('Histórico de desempenho'),
                    ),
                    const SizedBox(height: 18),
                    const SectionLabel('Origem do material'),
                    Text(
                      bank.origem,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusCard(Attempt? attempt, int progress, int drawn) {
    if (attempt == null) {
      return Sheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('Tentativa'),
            Text(
              'Nenhuma tentativa em andamento.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 6),
            Text(
              'Ligue a questão a partir do banco de ${widget.bank.questoes.length} questões — são sorteadas 10 diferentes a cada tentativa.',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      );
    }

    if (attempt.finished) {
      final byId = {for (final q in widget.bank.questoes) q.id: q};
      final score = scoreAttempt(attempt, byId);
      return Sheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('Tentativa concluída'),
            Text(
              'Nota final: ${score.percentLabel}',
              style: AppTextStyles.serifLarge.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              '${score.acertos} acertos · ${score.errados} errados · ${score.brancos} em branco · ${score.nulos} anuladas',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultsScreen(store: widget.store, bank: widget.bank),
                  ),
                );
              },
              child: const Text('Ver nota e resoluções'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryScreen(history: widget.history, store: widget.store),
                ),
              ),
              child: const Text('Histórico de desempenho'),
            ),
          ],
        ),
      );
    }

    return Sheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Tentativa em andamento'),
          Text(
            '$progress de $drawn questões respondidas',
            style: AppTextStyles.serifLarge.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 6),
          Text(
            'O progresso fica salvo neste aparelho até você finalizar a prova.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExamScreen(
                  store: widget.store,
                  bank: widget.bank,
                  history: widget.history,
                ),
              ),
            ),
            child: const Text('Retomar tentativa'),
          ),
        ],
      ),
    );
  }

  Widget _ruleRow(String rule) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3, right: 8),
            child: Text('◆', style: TextStyle(color: AppColors.gold, fontSize: 10)),
          ),
          Expanded(child: Text(rule, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  final int count;

  const _Cover({required this.count});

  @override
  Widget build(BuildContext context) {
    return Sheet(
      margin: const EdgeInsets.only(bottom: 0),
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Stamp(text: 'Enade', radius: 44),
          const SizedBox(height: 10),
          Text(
            'Caderno Enade',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: AppColors.maroonDeep,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Simulado de provas · 10 questões por tentativa',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 13.5,
              fontStyle: FontStyle.italic,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 1.4,
            color: AppColors.divider,
          ),
          const SizedBox(height: 10),
          Text(
            'banco de $count questões · respostas comentadas e fontes',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
