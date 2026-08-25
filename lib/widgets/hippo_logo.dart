import 'package:flutter/material.dart';

/// Custom Painter drawing a cute cartoon hippo head with a red & white pill capsule.
class HippoLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 120.0;

    // Paints
    final hippoBodyPaint = Paint()..color = const Color(0xFF8B5CF6); // Soft purple
    final hippoSnoutPaint = Paint()..color = const Color(0xFFDDD6FE); // Light purple snout
    final earInnerPaint = Paint()..color = const Color(0xFFF472B6); // Soft pink inner ear
    final eyePaint = Paint()..color = const Color(0xFF1F2937); // Dark eyes
    final eyeHighlightPaint = Paint()..color = Colors.white;
    final nostrilPaint = Paint()..color = const Color(0xFF6D28D9);
    final smilePaint = Paint()
      ..color = const Color(0xFF6D28D9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * scale
      ..strokeCap = StrokeCap.round;

    // 1. Left & Right Ears
    final leftEarCenter = Offset(center.dx - 32 * scale, center.dy - 30 * scale);
    final rightEarCenter = Offset(center.dx + 32 * scale, center.dy - 30 * scale);

    canvas.drawCircle(leftEarCenter, 12 * scale, hippoBodyPaint);
    canvas.drawCircle(leftEarCenter, 7 * scale, earInnerPaint);

    canvas.drawCircle(rightEarCenter, 12 * scale, hippoBodyPaint);
    canvas.drawCircle(rightEarCenter, 7 * scale, earInnerPaint);

    // 2. Main Head Base
    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - 10 * scale),
        width: 68 * scale,
        height: 60 * scale,
      ),
      Radius.circular(28 * scale),
    );
    canvas.drawRRect(headRect, hippoBodyPaint);

    // 3. Eyes
    final leftEye = Offset(center.dx - 16 * scale, center.dy - 18 * scale);
    final rightEye = Offset(center.dx + 16 * scale, center.dy - 18 * scale);
    canvas.drawCircle(leftEye, 5 * scale, eyePaint);
    canvas.drawCircle(rightEye, 5 * scale, eyePaint);
    canvas.drawCircle(
      Offset(leftEye.dx - 1.5 * scale, leftEye.dy - 1.5 * scale),
      1.8 * scale,
      eyeHighlightPaint,
    );
    canvas.drawCircle(
      Offset(rightEye.dx - 1.5 * scale, rightEye.dy - 1.5 * scale),
      1.8 * scale,
      eyeHighlightPaint,
    );

    // 4. Large Hippo Snout/Muzzle
    final snoutRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 12 * scale),
        width: 74 * scale,
        height: 44 * scale,
      ),
      Radius.circular(22 * scale),
    );
    canvas.drawRRect(snoutRect, hippoSnoutPaint);

    // 5. Nostrils
    canvas.drawCircle(
      Offset(center.dx - 14 * scale, center.dy + 6 * scale),
      4 * scale,
      nostrilPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + 14 * scale, center.dy + 6 * scale),
      4 * scale,
      nostrilPaint,
    );

    // 6. Cute Smile
    final smilePath = Path()
      ..addArc(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + 16 * scale),
          width: 20 * scale,
          height: 12 * scale,
        ),
        0.2,
        2.7,
      );
    canvas.drawPath(smilePath, smilePaint);

    // 7. Red & White Pill Capsule Icon (inside circle near top right of hippo)
    final pillCenter = Offset(center.dx + 26 * scale, center.dy - 20 * scale);
    canvas.save();
    canvas.translate(pillCenter.dx, pillCenter.dy);
    canvas.rotate(-0.4); // Angled pill

    final pillWidth = 14.0 * scale;
    final pillHeight = 28.0 * scale;
    final pillRect = Rect.fromCenter(
      center: Offset.zero,
      width: pillWidth,
      height: pillHeight,
    );

    // Red Top Half
    final redPaint = Paint()..color = const Color(0xFFEF4444);
    final redClip = Path()
      ..addRRect(RRect.fromRectAndRadius(pillRect, Radius.circular(7 * scale)));
    canvas.save();
    canvas.clipPath(redClip);
    canvas.drawRect(
      Rect.fromLTWH(
        -pillWidth / 2,
        -pillHeight / 2,
        pillWidth,
        pillHeight / 2,
      ),
      redPaint,
    );

    // White Bottom Half
    final whitePillPaint = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(-pillWidth / 2, 0, pillWidth, pillHeight / 2),
      whitePillPaint,
    );

    // Border line between capsule halves & pill outline
    final pillOutlinePaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * scale;
    canvas.drawRRect(
      RRect.fromRectAndRadius(pillRect, Radius.circular(7 * scale)),
      pillOutlinePaint,
    );
    canvas.drawLine(
      Offset(-pillWidth / 2, 0),
      Offset(pillWidth / 2, 0),
      pillOutlinePaint,
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A standalone Red & White Pill Capsule Icon widget.
class RedWhitePillIcon extends StatelessWidget {
  final double width;
  final double height;
  final double angle;

  const RedWhitePillIcon({
    super.key,
    this.width = 16,
    this.height = 32,
    this.angle = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(width / 2),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(width / 2),
          child: Column(
            children: [
              Expanded(
                child: Container(color: const Color(0xFFEF4444)), // Red
              ),
              Expanded(
                child: Container(color: Colors.white), // White
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hippo Logo Widget with white circular background and hippo cartoon + pill icons.
class HippoLogo extends StatelessWidget {
  final double circleSize;

  const HippoLogo({
    super.key,
    this.circleSize = 140.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // White circular logo container
        Container(
          width: circleSize,
          height: circleSize,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: CustomPaint(
              size: Size(circleSize * 0.85, circleSize * 0.85),
              painter: HippoLogoPainter(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Small pill capsule icon directly below the circle
        const RedWhitePillIcon(
          width: 14,
          height: 28,
          angle: 0.6,
        ),
      ],
    );
  }
}
