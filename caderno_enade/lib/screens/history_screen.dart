import 'package:flutter/material.dart';

import '../state/attempt_store.dart';
import '../state/history_store.dart';
import '../theme.dart';
import '../widgets.dart';

class HistoryScreen extends StatefulWidget {
  final HistoryStore history;
  final AttemptStore store;

  const HistoryScreen({
    super.key,
    required this.history,
    required this.store,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.history,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final records = widget.history.records;
    final themes = widget.history.temaAggregate();
    final weak = widget.history.recommendationThemes();
    final mean = widget.history.meanPercent;
    final best = widget.history.bestPercent;

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Histórico de desempenho'),
        actions: [
          if (records.isNotEmpty)
            IconButton(
              tooltip: 'Apagar histórico',
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => _confirmClear(context),
            ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeaderSummary(
                      attempts: records.length,
                      mean: mean,
                      best: best,
                    ),
                    const SizedBox(height: 16),
                    _ChartCard(records: records),
                    const SizedBox(height: 16),
                    _WeakThemesCard(themes: themes, weak: weak),
                    const SizedBox(height: 16),
                    _RecordsList(records: records),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Apagar histórico?',
            style: AppTextStyles.serifLarge.copyWith(fontSize: 19)),
        content: Text(
          'As tentativas finidas e o gráfico serão removidos deste aparelho.',
          style: AppTextStyles.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancelar',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkSoft)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await widget.history.clear();
    }
  }
}

class _HeaderSummary extends StatelessWidget {
  final int attempts;
  final double mean;
  final double best;

  const _HeaderSummary({
    required this.attempts,
    required this.mean,
    required this.best,
  });

  @override
  Widget build(BuildContext context) {
    return Sheet(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Row(
        children: [
          Expanded(child: _statCell('Tentativas', '$attempts')),
          Container(width: 1.2, height: 52, color: AppColors.divider),
          Expanded(
            child: _statCell(
              'Média',
              attempts == 0
                  ? '—'
                  : '${mean.toStringAsFixed(1).replaceAll('.', ',')}%',
            ),
          ),
          Container(width: 1.2, height: 52, color: AppColors.divider),
          Expanded(
            child: _statCell(
              'Melhor',
              attempts == 0
                  ? '—'
                  : '${best.toStringAsFixed(1).replaceAll('.', ',')}%',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCell(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Lora',
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.maroonDeep,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          style: AppTextStyles.smallCaps.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  final List<HistoryRecord> records;

  const _ChartCard({required this.records});

  @override
  Widget build(BuildContext context) {
    return Sheet(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SectionLabel('Evolução da nota'),
              if (records.isNotEmpty)
                Text(
                  '${records.length} tentativa${records.length == 1 ? '' : 's'}',
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                ),
            ],
          ),
          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Nenhuma tentativa finalizada ainda.\nFinalize uma tentativa para ver a evolução aqui.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.inkFaint,
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return SizedBox(
                  height: 230,
                  child: CustomPaint(
                    painter: _ChartPainter(records: records),
                    size: Size(constraints.maxWidth, 230),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<HistoryRecord> records;

  _ChartPainter({required this.records});

  static const Color _grid = AppColors.divider;
  static const Color _line = AppColors.maroon;
  static const Color _inkFaint = AppColors.inkFaint;

  @override
  void paint(Canvas canvas, Size size) {
    final left = 46.0;
    final right = 20.0;
    final top = 26.0;
    final bottom = 34.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    final n = records.length;
    if (w <= 0) return;

    // gridlines + rótulos de %
    final gridPaint = Paint()
      ..color = _grid
      ..strokeWidth = 1;
    for (var pct = 0; pct <= 100; pct += 25) {
      final y = top + h - (pct / 100) * h;
      canvas.drawLine(Offset(left, y), Offset(left + w, y), gridPaint);
      _drawText(canvas, '$pct%', Offset(6, y - 5), 9, _inkFaint, bold: false);
    }

    final points = <Offset>[];
    final step = w / (n == 1 ? 1 : n);
    for (var i = 0; i < n; i++) {
      final x = n == 1 ? left + w / 2 : left + step * (i + 0.5);
      final y = top + h - (records[i].percent.clamp(0, 100) / 100) * h;
      points.add(Offset(x, y));
    }

    if (n > 1) {
      // preenchimento suave sob a curva
      final fill = Path();
      fill.moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final p = points[i];
        final prev = points[i - 1];
        final cx = (prev.dx + p.dx) / 2;
        fill.cubicTo(cx, prev.dy, cx, p.dy, p.dx, p.dy);
      }
      fill.lineTo(points.last.dx, top + h);
      fill.lineTo(points.first.dx, top + h);
      fill.close();
      canvas.drawPath(
        fill,
        Paint()..color = _line.withValues(alpha: 0.07)..style = PaintingStyle.fill,
      );

      // linha
      final path = Path();
      path.moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final p = points[i];
        final prev = points[i - 1];
        final cx = (prev.dx + p.dx) / 2;
        path.cubicTo(cx, prev.dy, cx, p.dy, p.dx, p.dy);
      }
      final linePaint = Paint()
        ..color = _line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, linePaint);
    }

    for (var i = 0; i < n; i++) {
      final p = points[i];
      canvas.drawCircle(p, 6, Paint()..color = _line);
      canvas.drawCircle(p, 2.5, Paint()..color = AppColors.sheet);

      final label = records[i].percentLabel;
      _drawText(
        canvas,
        label,
        Offset(p.dx - _labelWidth(canvas, label, 10) / 2, p.dy - 24),
        10,
        _line,
        bold: true,
      );

      final indexLabel = 'T${i + 1}';
      _drawText(
        canvas,
        indexLabel,
        Offset(p.dx - _labelWidth(canvas, indexLabel, 9) / 2, size.height - bottom + 12),
        9,
        _inkFaint,
        bold: false,
      );
    }
  }

  double _labelWidth(Canvas canvas, String text, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Lora',
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    return tp.width;
  }

  void _drawText(Canvas canvas, String text, Offset offset, double size, Color color,
      {required bool bold}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Lora',
          fontSize: size,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) => old.records != records;
}

class _WeakThemesCard extends StatelessWidget {
  final List<TemaResumo> themes;
  final List<TemaResumo> weak;

  const _WeakThemesCard({required this.themes, required this.weak});

  @override
  Widget build(BuildContext context) {
    final hasData = themes.isNotEmpty;
    final weakNames = weak.map((t) => t.tema).join(', ');

    return Sheet(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('Onde treinar mais'),
          if (!hasData)
            Text(
              'Finalize uma tentativa para obter recomendações de conteúdo.',
              style: AppTextStyles.bodySmall.copyWith(fontStyle: FontStyle.italic),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(3),
                border: Border(left: BorderSide(color: AppColors.gold, width: 3)),
              ),
              child: Text(
                weak.isEmpty
                    ? 'Todos os temas do histórico estão em 100% de acertos — nenhum conteúdo precisa de reforço no momento. Mantenha o ritmo na próxima tentativa.'
                    : weak.length == 1
                    ? 'Para dar o próximo salto: reforce $weakNames. '
                        'Este tema acumulou apenas ${_sumPercent(weak)} de acertos na sua base de tentativas. '
                        'Priorize esse conteúdo na próxima revisão antes de nova tentativa.'
                    : 'Para dar o próximo salto: reforce $weakNames. '
                        'Esses temas acumularam apenas ${_sumPercent(weak)} de acertos na sua base de tentativas. '
                        'Priorize esses conteúdos na próxima revisão antes de nova tentativa.',
                style: AppTextStyles.body.copyWith(
                  fontSize: 14.5,
                  fontStyle: FontStyle.italic,
                  color: AppColors.ink,
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (hasData)
            ...themes.take(6).map((t) => _themeRow(t)),
        ],
      ),
    );
  }

  String _sumPercent(List<TemaResumo> weak) {
    if (weak.isEmpty) return '0%';
    final total = weak.fold<int>(0, (sum, t) => sum + t.total);
    final correct = weak.fold<int>(0, (sum, t) => sum + t.correct);
    return '${((correct / total) * 100).toStringAsFixed(0)}%';
  }

  Widget _themeRow(TemaResumo t) {
    final ratio = t.total == 0 ? 0.0 : t.correct / t.total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  t.tema,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                '${t.correct}/${t.total}  ·  ${t.percentLabel}',
                style: AppTextStyles.bodySmall.copyWith(fontSize: 12.5),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.paperDark,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: ratio.clamp(0.0, 1.0),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: ratio < 0.5 ? AppColors.ruby : ratio < 0.8 ? AppColors.gold : AppColors.sage,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordsList extends StatelessWidget {
  final List<HistoryRecord> records;

  const _RecordsList({required this.records});

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return const SizedBox();
    return Sheet(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('Tentativas'),
          ...records.asMap().entries.map((e) => _recordRow(e.key, e.value)),
        ],
      ),
    );
  }

  Widget _recordRow(int index, HistoryRecord record) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: index == 0
            ? null
            : Border(top: BorderSide(color: AppColors.divider, width: 1)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              'T${index + 1}',
              style: const TextStyle(
                fontFamily: 'Lora',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.maroonDeep,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel(record),
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 3),
                Text(
                  '${record.acertos} acertos · ${record.errados} erros · ${record.brancos} em branco · ${record.nulos} anuladas',
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
          Text(
            record.percentLabel,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.maroonDeep,
            ),
          ),
        ],
      ),
    );
  }

  String dateLabel(HistoryRecord record) {
    // pequeno rótulo de data da tentativa
    final d = record.finishedAt;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}
