import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/login_palette.dart';

/// Custom-painted Medical Teal heart logo with a centered white ECG pulse line.
class MedicalHeartLogo extends StatefulWidget {
  const MedicalHeartLogo({
    super.key,
    this.size = 76,
    this.animate = true,
  });

  final double size;
  final bool animate;

  @override
  State<MedicalHeartLogo> createState() => _MedicalHeartLogoState();
}

class _MedicalHeartLogoState extends State<MedicalHeartLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _pulseProgress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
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
        animation: _pulseProgress,
        builder: (context, _) {
          return CustomPaint(
            painter: _MedicalHeartPainter(
              pulseProgress: _pulseProgress.value,
            ),
          );
        },
      ),
    );
  }
}

class _MedicalHeartPainter extends CustomPainter {
  const _MedicalHeartPainter({required this.pulseProgress});

  final double pulseProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final heartPath = Path()
      ..moveTo(0.50 * w, 0.27 * h)
      // Left upper lobe
      ..cubicTo(
        0.41 * w,
        0.11 * h,
        0.12 * w,
        0.12 * h,
        0.09 * w,
        0.37 * h,
      )
      // Left lower taper to bottom point
      ..cubicTo(
        0.06 * w,
        0.58 * h,
        0.27 * w,
        0.76 * h,
        0.50 * w,
        0.91 * h,
      )
      // Right lower taper from bottom point
      ..cubicTo(
        0.73 * w,
        0.76 * h,
        0.94 * w,
        0.58 * h,
        0.91 * w,
        0.37 * h,
      )
      // Right upper lobe back to center cleft
      ..cubicTo(
        0.88 * w,
        0.12 * h,
        0.59 * w,
        0.11 * h,
        0.50 * w,
        0.27 * h,
      )
      ..close();

    // Soft teal ambient glow under the heart
    final shadowPaint = Paint()
      ..color = LoginPalette.medicalTeal.withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.save();
    canvas.translate(0, h * 0.05);
    canvas.drawPath(heartPath, shadowPaint);
    canvas.restore();

    // Heart fill in Medical Teal with subtle depth sheen
    final heartPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF24B8AD),
          LoginPalette.medicalTeal,
          LoginPalette.medicalTealDark,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(heartPath, heartPaint);

    // Subtle crisp inner highlight along upper edge
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawPath(heartPath, borderPaint);

    // Centered horizontal ECG / heartbeat pulse line clipped neatly inside heart
    canvas.save();
    canvas.clipPath(heartPath);

    final cy = 0.50 * h;
    final ecgPath = Path()
      ..moveTo(0.06 * w, cy)
      ..lineTo(0.28 * w, cy)
      // Subtle P-wave
      ..quadraticBezierTo(0.31 * w, cy - 0.045 * h, 0.34 * w, cy)
      ..lineTo(0.37 * w, cy)
      // Q dip
      ..lineTo(0.41 * w, cy + 0.075 * h)
      // R tall peak
      ..lineTo(0.48 * w, cy - 0.175 * h)
      // S deep dip
      ..lineTo(0.55 * w, cy + 0.165 * h)
      // Return to baseline & gentle T-wave
      ..lineTo(0.60 * w, cy)
      ..lineTo(0.64 * w, cy)
      ..quadraticBezierTo(0.68 * w, cy - 0.055 * h, 0.72 * w, cy)
      ..lineTo(0.94 * w, cy);

    final ecgPaint = Paint()
      ..color = LoginPalette.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.052).clamp(2.5, 5.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (pulseProgress >= 1.0) {
      canvas.drawPath(ecgPath, ecgPaint);
    } else {
      for (final PathMetric metric in ecgPath.computeMetrics()) {
        final extract = metric.extractPath(0, metric.length * pulseProgress);
        canvas.drawPath(extract, ecgPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MedicalHeartPainter oldDelegate) =>
      oldDelegate.pulseProgress != pulseProgress;
}
