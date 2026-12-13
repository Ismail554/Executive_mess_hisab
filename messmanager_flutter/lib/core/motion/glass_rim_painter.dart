import 'package:material_ui/material_ui.dart';

/// Paints the 1px specular rim around [GlassNavBar] (top-left highlight).
class GlassRimPainter extends CustomPainter {
  GlassRimPainter(this.radius, this.dark);

  final double radius;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: dark ? 0.28 : 0.85),
          Colors.white.withValues(alpha: dark ? 0.05 : 0.22),
          Colors.white.withValues(alpha: dark ? 0.14 : 0.55),
        ],
        stops: const [0, 0.55, 1],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(GlassRimPainter old) => old.radius != radius || old.dark != dark;
}
