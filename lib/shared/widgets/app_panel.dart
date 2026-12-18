import 'package:da_art_list/app/theme.dart';
import 'package:flutter/material.dart';

class AppPanel extends StatelessWidget {
  final Widget child;
  final double padding;
  final VoidCallback? onTap;
  final bool selected;
  final bool dashed;

  const AppPanel({
    super.key,
    required this.child,
    this.padding = 12,
    this.onTap,
    this.selected = false,
    this.dashed = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppColors.outline : AppColors.outlineSoft;
    final borderRadius = BorderRadius.circular(6);

    final container = Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: borderRadius,
        border: dashed ? null : Border.all(color: borderColor, width: 1),
      ),
      child: dashed
          ? CustomPaint(
              painter: _DashedBorderPainter(
                color: borderColor,
                strokeWidth: 1,
                dashLength: 4,
                gapLength: 4,
                borderRadius: borderRadius,
              ),
              child: child,
            )
          : child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: container,
      );
    }

    return container;
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  final BorderRadius borderRadius;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = borderRadius.toRRect(rect);

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        final segmentPath = metric.extractPath(distance, end);
        canvas.drawPath(segmentPath, paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
