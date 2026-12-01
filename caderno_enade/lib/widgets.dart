import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

class Sheet extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final bool rubyLine;

  const Sheet({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.rubyLine = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.fromLTRB(18, 8, 18, 10),
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.sheet,
        borderRadius: BorderRadius.circular(3),
        border: rubyLine
            ? Border(
                left: BorderSide(color: AppColors.ruby.withValues(alpha: 0.9), width: 3),
                top: BorderSide(color: AppColors.divider, width: 1.2),
                right: BorderSide(color: AppColors.divider, width: 1.2),
                bottom: BorderSide(color: AppColors.divider, width: 1.2),
              )
            : Border.all(color: AppColors.divider, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E2C271F),
            offset: Offset(0, 2),
            blurRadius: 5,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class MarginLine extends StatelessWidget {
  const MarginLine({super.key, this.top = 0, this.bottom = 0});

  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 20,
      top: top,
      bottom: bottom,
      child: Container(
        width: 1.5,
        color: AppColors.ruby.withValues(alpha: 0.5),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 8),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.smallCaps,
      ),
    );
  }
}

class ChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? selectedColor;

  const ChipButton({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? (selectedColor ?? AppColors.maroon) : AppColors.sheet,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? (selectedColor ?? AppColors.maroon) : AppColors.divider,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Lora',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.sheet : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class Stamp extends StatelessWidget {
  final String text;
  final double radius;

  const Stamp({super.key, required this.text, this.radius = 46});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.12,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.maroon.withValues(alpha: 0.75), width: 2.4),
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius - 9),
              border: Border.all(color: AppColors.maroon.withValues(alpha: 0.75), width: 1.4),
            ),
            child: Center(
              child: Text(
                text.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.5,
                  color: AppColors.maroon.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashedBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final Color? background;

  const DashedBox({
    super.key,
    required this.child,
    required this.color,
    this.padding = const EdgeInsets.all(12),
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(color),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(3),
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;

  _DashedBorderPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    const dash = 5.0;
    const gap = 4.0;
    const radius = 3.0;
    final rect = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);

    void dashLine(double startX, double startY, double endX, double endY) {
      final dx = endX - startX;
      final dy = endY - startY;
      final length = math.sqrt(dx * dx + dy * dy);
      final count = (length / (dash + gap)).floor();
      for (var i = 0; i <= count; i++) {
        final t0 = (i * (dash + gap)) / length;
        final t1 = ((i * (dash + gap)) + dash) / length;
        if (t1 > 1.0) break;
        canvas.drawLine(
          Offset(startX + dx * t0, startY + dy * t0),
          Offset(startX + dx * t1, startY + dy * t1),
          paint,
        );
      }
    }

    final r = radius;
    dashLine(r, rect.top, rect.right - r, rect.top);
    dashLine(rect.right, rect.top + r, rect.right, rect.bottom - r);
    dashLine(rect.right - r, rect.bottom, rect.left + r, rect.bottom);
    dashLine(rect.left, rect.bottom - r, rect.left, rect.top + r);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color;
}
