import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/login_palette.dart';

class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({
    super.key,
    required this.isBusy,
    required this.isGoogleLoading,
    required this.isAppleLoading,
    required this.onGooglePressed,
    required this.onApplePressed,
  });

  final bool isBusy;
  final bool isGoogleLoading;
  final bool isAppleLoading;
  final VoidCallback onGooglePressed;
  final VoidCallback onApplePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _OrDivider(),
        const SizedBox(height: 18),
        _SocialButton(
          label: 'Continue with Google',
          backgroundColor: LoginPalette.white,
          hoverColor: const Color(0xFFF8FAFC),
          foregroundColor: LoginPalette.darkNavy,
          borderColor: LoginPalette.border,
          leading: const _GoogleGLogo(size: 20),
          isLoading: isGoogleLoading,
          isDisabled: isBusy,
          onPressed: onGooglePressed,
        ),
        const SizedBox(height: 12),
        _SocialButton(
          label: 'Continue with Apple',
          backgroundColor: LoginPalette.appleDark,
          hoverColor: LoginPalette.appleDarkHover,
          foregroundColor: LoginPalette.white,
          leading: const _AppleLogo(size: 20, color: LoginPalette.white),
          isLoading: isAppleLoading,
          isDisabled: isBusy,
          onPressed: onApplePressed,
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: LoginPalette.border,
            thickness: 1,
            height: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'OR',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: LoginPalette.textSubtle,
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: LoginPalette.border,
            thickness: 1,
            height: 1,
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatefulWidget {
  const _SocialButton({
    required this.label,
    required this.backgroundColor,
    required this.hoverColor,
    required this.foregroundColor,
    required this.leading,
    required this.isLoading,
    required this.isDisabled,
    required this.onPressed,
    this.borderColor,
  });

  final String label;
  final Color backgroundColor;
  final Color hoverColor;
  final Color foregroundColor;
  final Color? borderColor;
  final Widget leading;
  final bool isLoading;
  final bool isDisabled;
  final VoidCallback onPressed;

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isDisabled;
    final bg = enabled
        ? (_hovered ? widget.hoverColor : widget.backgroundColor)
        : widget.backgroundColor.withValues(alpha: 0.72);

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 50,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: widget.borderColor != null
                  ? Border.all(
                      color: _hovered && enabled
                          ? const Color(0xFFC6D2E3)
                          : widget.borderColor!,
                    )
                  : null,
              boxShadow: enabled && _hovered
                  ? [
                      BoxShadow(
                        color: LoginPalette.darkNavy.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: enabled ? widget.onPressed : null,
                child: Center(
                  child: widget.isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: widget.foregroundColor,
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              widget.leading,
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  widget.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: widget.foregroundColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Official 4-color Google "G" vector emblem.
class _GoogleGLogo extends StatelessWidget {
  const _GoogleGLogo({this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    final stroke = s * 0.19;
    final rect = Rect.fromCircle(center: center, radius: (s - stroke) / 2);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Red top arc
    canvas.drawArc(
      rect,
      -math.pi * 0.80,
      math.pi * 0.56,
      false,
      arcPaint(const Color(0xFFEA4335)),
    );
    // Yellow left-bottom arc
    canvas.drawArc(
      rect,
      math.pi * 0.72,
      math.pi * 0.48,
      false,
      arcPaint(const Color(0xFFFBBC05)),
    );
    // Green bottom arc
    canvas.drawArc(
      rect,
      math.pi * 0.14,
      math.pi * 0.58,
      false,
      arcPaint(const Color(0xFF34A853)),
    );
    // Blue right arc
    canvas.drawArc(
      rect,
      -0.06,
      math.pi * 0.25,
      false,
      arcPaint(const Color(0xFF4285F4)),
    );

    // Blue horizontal bar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        s * 0.50,
        center.dy - stroke * 0.46,
        s * 0.46,
        stroke * 0.92,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Crisp vector Apple logo silhouette.
class _AppleLogo extends StatelessWidget {
  const _AppleLogo({this.size = 20, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AppleLogoPainter(color)),
    );
  }
}

class _AppleLogoPainter extends CustomPainter {
  const _AppleLogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Leaf
    final leaf = Path()
      ..moveTo(0.51 * w, 0.24 * h)
      ..cubicTo(0.51 * w, 0.14 * h, 0.58 * w, 0.06 * h, 0.67 * w, 0.05 * h)
      ..cubicTo(0.68 * w, 0.15 * h, 0.60 * w, 0.23 * h, 0.51 * w, 0.24 * h)
      ..close();
    canvas.drawPath(leaf, paint);

    // Apple body with characteristic right bite
    final body = Path()
      ..moveTo(0.83 * w, 0.41 * h)
      ..cubicTo(0.76 * w, 0.31 * h, 0.65 * w, 0.27 * h, 0.57 * w, 0.29 * h)
      ..cubicTo(0.52 * w, 0.31 * h, 0.48 * w, 0.31 * h, 0.43 * w, 0.29 * h)
      ..cubicTo(0.35 * w, 0.26 * h, 0.23 * w, 0.30 * h, 0.18 * w, 0.42 * h)
      ..cubicTo(0.11 * w, 0.57 * h, 0.17 * w, 0.80 * h, 0.29 * w, 0.91 * h)
      ..cubicTo(0.35 * w, 0.96 * h, 0.41 * w, 0.95 * h, 0.46 * w, 0.93 * h)
      ..cubicTo(0.50 * w, 0.91 * h, 0.53 * w, 0.91 * h, 0.57 * w, 0.93 * h)
      ..cubicTo(0.62 * w, 0.95 * h, 0.67 * w, 0.96 * h, 0.73 * w, 0.91 * h)
      ..cubicTo(0.79 * w, 0.85 * h, 0.84 * w, 0.76 * h, 0.86 * w, 0.68 * h)
      ..cubicTo(0.72 * w, 0.63 * h, 0.72 * w, 0.46 * h, 0.83 * w, 0.41 * h)
      ..close();
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(_AppleLogoPainter oldDelegate) => oldDelegate.color != color;
}
