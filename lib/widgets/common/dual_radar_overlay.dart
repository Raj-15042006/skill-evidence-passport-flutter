import 'dart:math';
import 'package:flutter/material.dart';

class DualRadarDataPoint {
  final String label;
  final double candidateValue; // 0.0 to 1.0
  final double benchmarkValue; // 0.0 to 1.0

  const DualRadarDataPoint({
    required this.label,
    required this.candidateValue,
    required this.benchmarkValue,
  });
}

class DualRadarOverlayWidget extends StatelessWidget {
  final List<DualRadarDataPoint> data;
  final String candidateName;
  final String roleTitle;
  final double size;

  const DualRadarOverlayWidget({
    super.key,
    required this.data,
    this.candidateName = 'Candidate Profile',
    this.roleTitle = 'Role Benchmark',
    this.size = 300,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: size,
        width: size,
        child: const Center(child: Text('No comparative data available', style: TextStyle(fontSize: 12))),
      );
    }

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final effectiveSize = min(constraints.maxWidth > 0 ? constraints.maxWidth : size, size);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: effectiveSize,
                width: effectiveSize,
                child: CustomPaint(
                  size: Size(effectiveSize, effectiveSize),
                  painter: _DualRadarPainter(data: data),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 6,
                children: [
                  _legendItem(const Color(0xFF6366F1), candidateName),
                  _legendItem(const Color(0xFF10B981), roleTitle),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DualRadarPainter extends CustomPainter {
  final List<DualRadarDataPoint> data;

  _DualRadarPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 * 0.68;
    final int sides = data.length;
    if (sides < 3) return;

    final double angleStep = (2 * pi) / sides;

    final gridPaint = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final axisPaint = Paint()
      ..color = const Color(0xFF475569)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Rings
    for (int ring = 1; ring <= 4; ring++) {
      final ringRadius = radius * (ring / 4.0);
      final ringPath = Path();
      for (int i = 0; i < sides; i++) {
        final angle = i * angleStep - pi / 2;
        final x = center.dx + ringRadius * cos(angle);
        final y = center.dy + ringRadius * sin(angle);
        if (i == 0) {
          ringPath.moveTo(x, y);
        } else {
          ringPath.lineTo(x, y);
        }
      }
      ringPath.close();
      canvas.drawPath(ringPath, gridPaint);
    }

    final candPath = Path();
    final benchPath = Path();
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i < sides; i++) {
      final angle = i * angleStep - pi / 2;
      final spokeX = center.dx + radius * cos(angle);
      final spokeY = center.dy + radius * sin(angle);
      canvas.drawLine(center, Offset(spokeX, spokeY), axisPaint);

      // Candidate Point
      final double cVal = data[i].candidateValue.clamp(0.1, 1.0);
      final cx = center.dx + (radius * cVal) * cos(angle);
      final cy = center.dy + (radius * cVal) * sin(angle);

      // Benchmark Point
      final double bVal = data[i].benchmarkValue.clamp(0.1, 1.0);
      final bx = center.dx + (radius * bVal) * cos(angle);
      final by = center.dy + (radius * bVal) * sin(angle);

      if (i == 0) {
        candPath.moveTo(cx, cy);
        benchPath.moveTo(bx, by);
      } else {
        candPath.lineTo(cx, cy);
        benchPath.lineTo(bx, by);
      }

      // Draw Labels safely bounded
      final labelOffsetDist = radius + (size.width < 250 ? 12 : 18);
      final labelX = center.dx + labelOffsetDist * cos(angle);
      final labelY = center.dy + labelOffsetDist * sin(angle);

      textPainter.text = TextSpan(
        text: data[i].label,
        style: TextStyle(
          color: const Color(0xFF94A3B8),
          fontSize: size.width < 250 ? 9 : 10,
          fontWeight: FontWeight.w600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (labelX - textPainter.width / 2).clamp(0, size.width - textPainter.width),
          (labelY - textPainter.height / 2).clamp(0, size.height - textPainter.height),
        ),
      );
    }

    candPath.close();
    benchPath.close();

    // Benchmark polygon (Green)
    canvas.drawPath(
      benchPath,
      Paint()
        ..color = const Color(0x2210B981)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      benchPath,
      Paint()
        ..color = const Color(0xFF10B981)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Candidate polygon (Indigo)
    canvas.drawPath(
      candPath,
      Paint()
        ..color = const Color(0x336366F1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      candPath,
      Paint()
        ..color = const Color(0xFF6366F1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _DualRadarPainter oldDelegate) => oldDelegate.data != data;
}
