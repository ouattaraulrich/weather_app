import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../utils/theme_provider.dart';

/// Effet "liquid glass" : flou + saturation du fond, remplissage en dégradé
/// et liseré lumineux (reflet en haut à gauche, rebond en bas à droite).
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double blur;

  const GlassContainer({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding,
    this.blur = 16,
  });

  static final ColorFilter _saturate = ColorFilter.matrix(_saturation(1.6));

  static List<double> _saturation(double s) {
    final r = 0.2126 * (1 - s), g = 0.7152 * (1 - s), b = 0.0722 * (1 - s);
    return [
      r + s,
      g,
      b,
      0,
      0,
      r,
      g + s,
      b,
      0,
      0,
      r,
      g,
      b + s,
      0,
      0,
      0,
      0,
      0,
      1,
      0
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final borderRadius = BorderRadius.circular(radius);

    // Ombre hors du ClipRRect, sinon elle est coupée.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F000000), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: _saturate,
            inner: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          ),
          child: CustomPaint(
            foregroundPainter: _RimPainter(radius: radius, isDark: isDark),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.glassFill(isDark),
                  stops: const [0, 0.45, 1],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _RimPainter extends CustomPainter {
  final double radius;
  final bool isDark;

  const _RimPainter({required this.radius, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    const w = 1.2;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
        rect.deflate(w / 2), Radius.circular(radius - w / 2));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          isDark ? const Color(0x80FFFFFF) : const Color(0xD9FFFFFF),
          const Color(0x0FFFFFFF),
          const Color(0x4DFFFFFF),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.radius != radius || old.isDark != isDark;
}

/// Bouton rond en verre avec un léger effet d'enfoncement au toucher.
class GlassButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double radius;
  final double size;
  final double padding;

  const GlassButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.radius = 22,
    this.size = 22,
    this.padding = 12,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  void _setPressed(bool v) => setState(() => _pressed = v);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          child: AnimatedScale(
            scale: _pressed ? 0.9 : 1,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: GlassContainer(
              radius: widget.radius,
              blur: 12,
              padding: EdgeInsets.all(widget.padding),
              child: Icon(
                widget.icon,
                color: enabled ? Colors.white : Colors.white38,
                size: widget.size,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fond météo : dégradé + halos de lumière flous, pour que le verre
/// ait quelque chose à réfracter.
class GlassBackground extends StatelessWidget {
  final Gradient gradient;
  final bool isDark;

  const GlassBackground(
      {super.key, required this.gradient, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(gradient: gradient),
          ),
          const _Orb(
              alignment: Alignment(-1.3, -0.75),
              size: 340,
              color: Color(0x59FFFFFF)),
          const _Orb(
              alignment: Alignment(1.4, -0.05),
              size: 300,
              color: Color(0x4DFFD27F)),
          const _Orb(
              alignment: Alignment(-0.7, 1.15),
              size: 320,
              color: Color(0x407FD8FF)),
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            color: AppColors.overlay(isDark),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  final Alignment alignment;
  final double size;
  final Color color;

  const _Orb(
      {required this.alignment, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
        ),
      ),
    );
  }
}
