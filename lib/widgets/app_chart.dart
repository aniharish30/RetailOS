import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

class RevenueChartPoint {
  final String label;
  final double value;

  const RevenueChartPoint(this.label, this.value);
}

class AppRevenueChart extends StatelessWidget {
  final List<RevenueChartPoint> points;
  final double height;

  const AppRevenueChart({
    required this.points,
    this.height = 140,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();

    final maxValue = points.map((p) => p.value).reduce((a, b) => a > b ? a : b);
    final minValue = points.map((p) => p.value).reduce((a, b) => a < b ? a : b);

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _RevenueChartPainter(
                points: points,
                maxValue: maxValue,
                minValue: minValue * 0.85,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: points.map((p) {
              return Text(
                p.label,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _RevenueChartPainter extends CustomPainter {
  final List<RevenueChartPoint> points;
  final double maxValue;
  final double minValue;

  _RevenueChartPainter({
    required this.points,
    required this.maxValue,
    required this.minValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final range = (maxValue - minValue) == 0 ? 1.0 : (maxValue - minValue);
    final dx = size.width / (points.length - 1);

    final linePath = Path();
    final fillPath = Path();

    final List<Offset> offsets = [];
    for (int i = 0; i < points.length; i++) {
      final normalizedY = (points[i].value - minValue) / range;
      final x = i * dx;
      final y = size.height - (normalizedY * (size.height - 16)) - 8;
      offsets.add(Offset(x, y));
    }

    linePath.moveTo(offsets[0].dx, offsets[0].dy);
    fillPath.moveTo(offsets[0].dx, size.height);
    fillPath.lineTo(offsets[0].dx, offsets[0].dy);

    for (int i = 0; i < offsets.length - 1; i++) {
      final current = offsets[i];
      final next = offsets[i + 1];
      final controlPoint1 = Offset(current.dx + (next.dx - current.dx) / 2, current.dy);
      final controlPoint2 = Offset(current.dx + (next.dx - current.dx) / 2, next.dy);

      linePath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        next.dx,
        next.dy,
      );

      fillPath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        next.dx,
        next.dy,
      );
    }

    fillPath.lineTo(offsets.last.dx, size.height);
    fillPath.close();

    // Gradient fill under curve
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.primary.withOpacity(0.28),
        AppColors.primary.withOpacity(0.0),
      ],
    );

    final fillPaint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Glowing line
    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, linePaint);

    // Draw active dot on the last point
    final lastPoint = offsets.last;
    final dotGlowPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(lastPoint, 8, dotGlowPaint);

    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(lastPoint, 4, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _RevenueChartPainter oldDelegate) => true;
}
