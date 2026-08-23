import 'dart:math';
import 'package:flutter/material.dart';

class RadarChartDataPoint {
  final String label;
  final double value; // 0.0 to 1.0

  const RadarChartDataPoint({
    required this.label,
    required this.value,
  });
}

class RadarChartWidget extends StatelessWidget {
  final List<RadarChartDataPoint> data;
  final Color polygonColor;
  final Color fillColor;
  final double size;

  const RadarChartWidget({
    super.key,
    required this.data,
    this.polygonColor = const Color(0xFF6366F1),
    this.fillColor = const Color(0x336366F1),
    this.size = 280,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: size,
        width: size,
        child: const Center(
          child: Text('No skill data for radar visualization', style: TextStyle(fontSize: 12)),
        ),
      );
    }

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final effectiveSize = min(constraints.maxWidth > 0 ? constraints.maxWidth : size, size);
          return SizedBox(
            height: effectiveSize,
            width: effectiveSize,
            child: CustomPaint(
              size: Size(effectiveSize, effectiveSize),
              painter: _RadarChartPainter(
                data: data,
                polygonColor: polygonColor,
                fillColor: fillColor,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RadarChartPainter extends CustomPainter {
  final List<RadarChartDataPoint> data;
  final Color polygonColor;
  final Color fillColor;

  _RadarChartPainter({
    required this.data,
    required this.polygonColor,
    required this.fillColor,
  });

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

    // Draw concentric web rings (25%, 50%, 75%, 100%)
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

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final valuePath = Path();

    for (int i = 0; i < sides; i++) {
      final angle = i * angleStep - pi / 2;
      final spokeX = center.dx + radius * cos(angle);
      final spokeY = center.dy + radius * sin(angle);
      canvas.drawLine(center, Offset(spokeX, spokeY), axisPaint);

      // Data point position
      final double normalizedVal = data[i].value.clamp(0.1, 1.0);
      final pointX = center.dx + (radius * normalizedVal) * cos(angle);
      final pointY = center.dy + (radius * normalizedVal) * sin(angle);

      if (i == 0) {
        valuePath.moveTo(pointX, pointY);
      } else {
        valuePath.lineTo(pointX, pointY);
      }

      // Draw vertex dot
      final dotPaint = Paint()..color = polygonColor;
      canvas.drawCircle(Offset(pointX, pointY), 3.5, dotPaint);

      // Draw label safely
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

    valuePath.close();

    // Fill data polygon
    final polyFillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(valuePath, polyFillPaint);

    // Stroke data polygon
    final polyStrokePaint = Paint()
      ..color = polygonColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(valuePath, polyStrokePaint);
  }

  @override
  bool shouldRepaint(covariant _RadarChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.polygonColor != polygonColor ||
        oldDelegate.fillColor != fillColor;
  }
}
