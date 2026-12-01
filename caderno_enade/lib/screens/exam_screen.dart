import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../models/question.dart';
import '../screens/answer_card_screen.dart';
import '../screens/results_screen.dart';
import '../state/attempt_store.dart';
import '../state/history_store.dart';
import '../state/scoring.dart';
import '../theme.dart';
import '../widgets.dart';

class ExamScreen extends StatefulWidget {
  final AttemptStore store;
  final QuestionBank bank;
  final HistoryStore history;

  const ExamScreen({
    super.key,
    required this.store,
    required this.bank,
    required this.history,
  });

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  int _index = 0;
  int? _lastDrawnId;
  bool _notesExpanded = true;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final attempt = widget.store.current;
    if (attempt == null) {
      return _emptyState(context);
    }

    final byId = {for (final q in widget.bank.questoes) q.id: q};
    final drawn = attempt.drawnIds;
    if (_index >= drawn.length) _index = 0;
    if (_lastDrawnId != drawn[0]) {
      _lastDrawnId = drawn[0];
      _index = 0;
    }

    final qId = drawn[_index];
    final question = byId[qId];
    if (question == null) {
      return Scaffold(
        backgroundColor: AppColors.paper,
        body: Center(
          child: Text('Questão $qId não encontrada no banco.', style: AppTextStyles.body),
        ),
      );
    }

    final progress = widget.store.progressFor(qId);
    final score = scoreAttempt(attempt, byId);

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Tentativa'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Cartão-resposta',
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AnswerCardScreen(store: widget.store, bank: widget.bank),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _ProgressBand(
              index: _index,
              total: drawn.length,
              score: score,
              answered: progressCount(attempt),
              finished: attempt.finished,
            ),
            Expanded(
              child: _QuestionSheet(
                index: _index,
                question: question,
                progress: progress,
                onToggleAnswer: (letter) =>
                    widget.store.toggleAnswer(qId, letter),
                onToggleTick: (letter) =>
                    widget.store.toggleTick(qId, letter),
                onSetNotes: (text) => widget.store.setNotes(qId, text),
                notesExpanded: _notesExpanded,
                onToggleNotes: () => setState(() => _notesExpanded = !_notesExpanded),
              ),
            ),
            _NavigationBar(
              index: _index,
              total: drawn.length,
              answeredIndexes: List<int>.generate(drawn.length, (i) => i)
                  .where((i) => widget.store.progressFor(drawn[i]).answered)
                  .toSet(),
              onIndex: (i) => setState(() => _index = i),
            ),
            _BottomBar(
              finished: attempt.finished,
              onFinalizar: () async {
                final attempt = widget.store.current;
                final byId2 = {for (final q in widget.bank.questoes) q.id: q};
                final confirmed = await _confirmFinish(context);
                if (confirmed == true && context.mounted && attempt != null) {
                  final score = scoreAttempt(attempt, byId2);
                  await widget.store.markFinished();
                  if (!context.mounted) return;
                  await widget.history.add(
                    HistoryRecord.fromAttempt(score, attempt, DateTime.now()),
                  );
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ResultsScreen(store: widget.store, bank: widget.bank),
                    ),
                  );
                }
              },
              onCartao: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AnswerCardScreen(store: widget.store, bank: widget.bank),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int progressCount(Attempt attempt) {
    return attempt.progress.values.where((p) => p.answered).length;
  }

  Widget _emptyState(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(title: const Text('Tentativa')),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nenhuma tentativa em andamento.',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Comece uma nova tentativa pela capa do caderno.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Voltar à capa'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmFinish(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Finalizar prova?', style: AppTextStyles.serifLarge.copyWith(fontSize: 19)),
        content: Text(
          'Ao finalizar, a nota será calculada e a revisão com as fontes ficará aberta. Após isso, a tentativa não poderá ser alterada.',
          style: AppTextStyles.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Continuar', style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkSoft)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );
  }
}

class _ProgressBand extends StatelessWidget {
  final int index;
  final int total;
  final AttemptScore score;
  final int answered;
  final bool finished;

  const _ProgressBand({
    required this.index,
    required this.total,
    required this.score,
    required this.answered,
    required this.finished,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.sheet,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Questão ${index + 1} de $total',
                style: AppTextStyles.serifLarge.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(
                '$answered respondidas',
                style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (index + 1) / total,
              minHeight: 8,
              backgroundColor: AppColors.paperDark,
              color: finished ? AppColors.sage : AppColors.maroon,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.check_circle_outline, size: 14, color: AppColors.sage),
              const SizedBox(width: 4),
              Text(
                finished ? 'Finalizada — revisão disponível' : 'progresso salvo automaticamente neste aparelho',
                style: AppTextStyles.bodySmall.copyWith(fontSize: 11, color: AppColors.inkFaint),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavigationBar extends StatelessWidget {
  final int index;
  final int total;
  final Set<int> answeredIndexes;
  final ValueChanged<int> onIndex;

  const _NavigationBar({
    required this.index,
    required this.total,
    required this.answeredIndexes,
    required this.onIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.sheet,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider, width: 1.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 22),
            tooltip: 'Anterior',
            onPressed: index > 0 ? () => onIndex(index - 1) : null,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(total, (i) {
                final selected = i == index;
                final answered = answeredIndexes.contains(i);
                return InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => onIndex(i),
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? AppColors.maroon
                          : answered
                              ? AppColors.sage
                              : AppColors.sheet,
                      border: Border.all(
                        color: selected ? AppColors.maroon : answered ? AppColors.sage : AppColors.divider,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      '',
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: (selected || answered) ? AppColors.sheet : AppColors.inkSoft,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, size: 22),
            tooltip: 'Próximo',
            onPressed: index < total - 1 ? () => onIndex(index + 1) : null,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final bool finished;
  final VoidCallback onFinalizar;
  final VoidCallback onCartao;

  const _BottomBar({
    required this.finished,
    required this.onFinalizar,
    required this.onCartao,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.paper,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onCartao,
              child: const Text('Cartão-resposta'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: finished ? null : onFinalizar,
              child: Text(finished ? 'Finalizada' : 'Finalizar prova'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionSheet extends StatelessWidget {
  final int index;
  final Question question;
  final QuestionProgress progress;
  final ValueChanged<String> onToggleAnswer;
  final ValueChanged<String> onToggleTick;
  final ValueChanged<String> onSetNotes;
  final bool notesExpanded;
  final VoidCallback onToggleNotes;

  const _QuestionSheet({
    required this.index,
    required this.question,
    required this.progress,
    required this.onToggleAnswer,
    required this.onToggleTick,
    required this.onSetNotes,
    required this.notesExpanded,
    required this.onToggleNotes,
  });

  @override
  Widget build(BuildContext context) {
    final letters = question.letters;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
      child: Sheet(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(30, 16, 16, 16),
        rubyLine: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _QuestionHeader(index: index, question: question),
            const SizedBox(height: 10),
            Text(
              question.enunciado,
              style: AppTextStyles.serifLarge.copyWith(fontSize: 19, fontWeight: FontWeight.w700, height: 1.32),
            ),
            if (question.contexto.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _ContextBox(contexto: question.contexto),
            ],
            if (question.apoio.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _ApoioBox(apoio: question.apoio),
            ],
            const SizedBox(height: 14),
            const SectionLabel('Alternativas'),
            ...letters.map(
              (letter) => _AlternativeTile(
                letter: letter,
                text: question.alternativas[letter] ?? '',
                selected: progress.answer == letter,
                ticked: progress.ticks.contains(letter),
                onSelect: () => onToggleAnswer(letter),
                onTick: () => onToggleTick(letter),
              ),
            ),
            const SizedBox(height: 14),
            _Scratchpad(
              questionId: question.id,
              index: index,
              notes: progress.notes,
              expanded: notesExpanded,
              onToggle: onToggleNotes,
              onSetNotes: onSetNotes,
            ),
          ],
        ),
      ),
    );
  }
}


class _QuestionHeader extends StatelessWidget {
  final int index;
  final Question question;

  const _QuestionHeader({required this.index, required this.question});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Questão ${index + 1} · ${question.tema}',
          style: const TextStyle(
            fontFamily: 'Lora',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.maroonDeep,
          ),
        ),
        Text(
          '#${question.id}',
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 12,
            color: AppColors.inkFaint,
          ),
        ),
      ],
    );
  }
}


class _ContextBox extends StatelessWidget {
  final String contexto;

  const _ContextBox({required this.contexto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.paperDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(3),
        border: Border(left: BorderSide(color: AppColors.gold, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Contexto'),
          Text(
            contexto,
            style: AppTextStyles.body.copyWith(fontSize: 14, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _ApoioBox extends StatelessWidget {
  final String apoio;

  const _ApoioBox({required this.apoio});

  @override
  Widget build(BuildContext context) {
    return DashedBox(
      color: AppColors.inkSoft.withValues(alpha: 0.45),
      background: AppColors.sheet,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Apoio'),
          Text(
            apoio,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlternativeTile extends StatelessWidget {
  final String letter;
  final String text;
  final bool selected;
  final bool ticked;
  final VoidCallback onSelect;
  final VoidCallback onTick;

  const _AlternativeTile({
    required this.letter,
    required this.text,
    required this.selected,
    required this.ticked,
    required this.onSelect,
    required this.onTick,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        color: selected ? AppColors.maroon.withValues(alpha: 0.08) : AppColors.sheet,
        border: Border.all(
          color: selected ? AppColors.maroon : AppColors.divider,
          width: selected ? 1.6 : 1.1,
        ),
      ),
      child: Row(
        children: [
          // letra
          InkWell(
            borderRadius: BorderRadius.circular(3),
            onTap: onSelect,
            child: Container(
              width: 40,
              padding: const EdgeInsets.symmetric(vertical: 14),
              alignment: Alignment.center,
              color: selected ? AppColors.maroon : AppColors.sheet,
              child: Text(
                letter,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: selected ? AppColors.sheet : AppColors.ink,
                ),
              ),
            ),
          ),
          // texto
          Expanded(
            child: InkWell(
              onTap: onSelect,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                child: Text(
                  text,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 14.5,
                    color: selected ? AppColors.maroonDeep : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
          // tique independente
          InkWell(
            onTap: onTick,
            child: Container(
              width: 44,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: AppColors.divider, width: 1)),
                color: ticked ? AppColors.gold.withValues(alpha: 0.25) : null,
              ),
              child: Text(
                ticked ? '✓' : '',
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.sage,
                ),
              ),
            ),
          ),
          // radio
          InkWell(
            onTap: onSelect,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.maroon : AppColors.inkFaint,
                    width: 1.6,
                  ),
                  gradient: selected
                      ? const RadialGradient(colors: [AppColors.maroon, AppColors.maroonDeep])
                      : null,
                ),
                child: selected ? const Icon(Icons.check, size: 15, color: AppColors.sheet) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Scratchpad extends StatefulWidget {
  final int questionId;
  final int index;
  final String notes;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onSetNotes;

  const _Scratchpad({
    required this.questionId,
    required this.index,
    required this.notes,
    required this.expanded,
    required this.onToggle,
    required this.onSetNotes,
  });

  @override
  State<_Scratchpad> createState() => _ScratchpadState();
}

class _ScratchpadState extends State<_Scratchpad> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.notes);
  }

  @override
  void didUpdateWidget(covariant _Scratchpad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questionId != widget.questionId && _controller.text != widget.notes) {
      _controller.text = widget.notes;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DashedBox(
      color: AppColors.divider,
      background: AppColors.paperDark.withValues(alpha: 0.45),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(3),
            onTap: widget.onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  Icon(Icons.edit_note, size: 17, color: AppColors.inkSoft),
                  const SizedBox(width: 8),
                  Text(
                    'Rascunho — Questão ${widget.index + 1}',
                    style: AppTextStyles.smallCaps.copyWith(color: AppColors.inkSoft),
                  ),
                  const Spacer(),
                  if (!widget.expanded)
                    Text(
                      widget.notes.trim().isEmpty
                          ? 'vazio'
                          : widget.notes.trim().replaceAll('\n', ' · '),
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 11, fontStyle: FontStyle.italic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(width: 6),
                  Icon(widget.expanded ? Icons.expand_more : Icons.chevron_right, size: 20, color: AppColors.inkSoft),
                ],
              ),
            ),
          ),
          if (widget.expanded) ...[
            const Divider(height: 1, color: AppColors.divider),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: TextField(
                controller: _controller,
                maxLines: 14,
                minLines: 4,
                style: AppTextStyles.body.copyWith(fontSize: 14, height: 1.6),
                decoration: InputDecoration(
                  hintText: 'Anotações, cálculos ou ideias desta questão…',
                  hintStyle: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic),
                  border: InputBorder.none,
                ),
                onChanged: widget.onSetNotes,
              ),
            ),
          ],
        ],
      ),
    );
  }
}


