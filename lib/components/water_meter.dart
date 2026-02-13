import 'package:flutter/material.dart';
import 'dart:math';

import 'package:plant_watering_app/utils/app_colors.dart';

class WaterMeter extends StatefulWidget {
  final double percentage; // 0.0 to 1.0
  final double size; // diameter

  const WaterMeter({super.key, required this.percentage, this.size = 150});

  @override
  State<WaterMeter> createState() => _WaterMeterState();
}

class _WaterMeterState extends State<WaterMeter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(); // animate continuously
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _WaveCirclePainter(
              waveAnimation: _controller.value,
              percentage: widget.percentage,
            ),
          );
        },
      ),
    );
  }
}

class _WaveCirclePainter extends CustomPainter {
  final double waveAnimation;
  final double percentage;

  _WaveCirclePainter({required this.waveAnimation, required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final center = Offset(radius, radius);

    // 1. Draw the circle border (optional, depends if you want it on top)
    final borderPaint = Paint()
      ..color = AppColors.lightGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    // 2. Clip to the circle
    canvas.save();
    Path clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.clipPath(clipPath);

    // --- NEW: Draw the white background ---
    final backgroundPaint = Paint()
      ..color = AppColors.backgroundWhite
      ..style = PaintingStyle.fill;

    // Fill the entire clipped area with white
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      backgroundPaint,
    );
    // --------------------------------------

    // 3. Wave paint
    final wavePaint = Paint()
      ..color = AppColors.lightGreen
      ..style = PaintingStyle.fill;

    final waveHeight = 6.0;
    final waveLength = size.width;
    final fillHeight = size.height * (1 - percentage);

    Path wavePath = Path();
    wavePath.moveTo(0, size.height + 20); // Using the fix from earlier
    wavePath.lineTo(0, fillHeight);

    for (double x = 0; x <= size.width; x++) {
      double y =
          waveHeight * sin(2 * pi / waveLength * x + waveAnimation * 2 * pi) +
          fillHeight;
      wavePath.lineTo(x, y);
    }

    wavePath.lineTo(size.width, size.height + 20);
    wavePath.close();

    canvas.drawPath(wavePath, wavePaint);
    canvas.restore();

    // Finally, draw the border on top so it's crisp
    canvas.drawCircle(center, radius, borderPaint);

    // Draw percentage text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${(percentage * 100).toInt()}%',
        style: TextStyle(
          fontSize: size.width * 0.25,
          fontWeight: FontWeight.w500,
          color: AppColors.darkGreen,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _WaveCirclePainter oldDelegate) =>
      oldDelegate.waveAnimation != waveAnimation ||
      oldDelegate.percentage != percentage;
}
