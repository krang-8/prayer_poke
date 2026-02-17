import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:prayer_poke/core/constants/colors.dart';

class GeometricBackground extends StatelessWidget {
  final Widget child;
  final bool usePrimaryColor;

  const GeometricBackground({
    super.key,
    required this.child,
    this.usePrimaryColor = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: GeometricPatternPainter(
              color: usePrimaryColor 
                  ? AppColors.primary.withOpacity(0.03)
                  : AppColors.secondary.withOpacity(0.03),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class GeometricPatternPainter extends CustomPainter {
  final Color color;
  
  GeometricPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const spacing = 60.0;
    const radius = spacing / 2;

    for (double y = 0; y < size.height + spacing; y += spacing * 0.866) {
      final offset = (y / (spacing * 0.866)).round() % 2 == 0 ? 0.0 : spacing / 2;
      
      for (double x = -spacing; x < size.width + spacing; x += spacing) {
        _drawStarPattern(canvas, Offset(x + offset, y), radius, paint);
      }
    }
  }

  void _drawStarPattern(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 8;
      final outerPoint = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      
      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      
      final innerAngle = angle + math.pi / 8;
      final innerRadius = radius * 0.4;
      final innerPoint = Offset(
        center.dx + innerRadius * math.cos(innerAngle),
        center.dy + innerRadius * math.sin(innerAngle),
      );
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();
    
    canvas.drawPath(path, paint);

    canvas.drawCircle(center, radius * 0.15, paint..style = PaintingStyle.fill);
    paint.style = PaintingStyle.stroke;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class IslamicBorder extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;

  const IslamicBorder({
    super.key,
    required this.child,
    this.borderColor = AppColors.primary,
    this.borderWidth = 2,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: IslamicBorderPainter(
        borderColor: borderColor,
        borderWidth: borderWidth,
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }
}

class IslamicBorderPainter extends CustomPainter {
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;

  IslamicBorderPainter({
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = borderColor
      ..strokeWidth = borderWidth
      ..style = PaintingStyle.stroke;

    final rect = Rect.fromLTWH(
      borderWidth / 2,
      borderWidth / 2,
      size.width - borderWidth,
      size.height - borderWidth,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius),
    );
    canvas.drawRRect(rrect, paint);

    _drawCornerDecorations(canvas, size, paint);
  }

  void _drawCornerDecorations(Canvas canvas, Size size, Paint paint) {
    final cornerSize = 12.0;
    final corners = [
      Offset(borderWidth, borderWidth),
      Offset(size.width - borderWidth, borderWidth),
      Offset(borderWidth, size.height - borderWidth),
      Offset(size.width - borderWidth, size.height - borderWidth),
    ];

    for (var corner in corners) {
      final path = Path();
      path.moveTo(corner.dx, corner.dy + cornerSize);
      path.lineTo(corner.dx, corner.dy);
      path.lineTo(corner.dx + cornerSize, corner.dy);
      canvas.drawPath(path, paint..strokeWidth = borderWidth);
    }

    final dotPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;

    for (var corner in corners) {
      Offset dotCenter;
      if (corner.dx > size.width / 2 && corner.dy < size.height / 2) {
        dotCenter = Offset(corner.dx - cornerSize / 2, corner.dy + cornerSize / 2);
      } else if (corner.dx < size.width / 2 && corner.dy < size.height / 2) {
        dotCenter = Offset(corner.dx + cornerSize / 2, corner.dy + cornerSize / 2);
      } else if (corner.dx > size.width / 2 && corner.dy > size.height / 2) {
        dotCenter = Offset(corner.dx - cornerSize / 2, corner.dy - cornerSize / 2);
      } else {
        dotCenter = Offset(corner.dx + cornerSize / 2, corner.dy - cornerSize / 2);
      }
      canvas.drawCircle(dotCenter, 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
