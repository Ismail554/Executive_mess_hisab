import 'package:material_ui/material_ui.dart';
import 'motion.dart';

/// Smoothly counts numeric balances/totals using tabular figures.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    required this.format,
    this.from,
    this.style,
    this.duration = Motion.long,
    this.curve = Motion.standard,
  });

  final double value;
  final double? from;
  final String Function(double value) format;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from ?? value, end: value),
      duration: Motion.of(context, duration),
      curve: curve,
      builder: (context, v, _) => Text(
        format(v),
        style: base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

/// Odometer-style character roll animation for counters and steppers.
class RollingText extends StatelessWidget {
  const RollingText(
    this.text, {
    super.key,
    this.style,
    this.duration = Motion.base,
    this.up = true,
  });

  final String text;
  final TextStyle? style;
  final Duration duration;
  final bool up;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? DefaultTextStyle.of(context).style).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final d = Motion.of(context, duration);
    final chars = text.characters.toList();
    final dy = up ? 0.55 : -0.55;

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: AnimatedSize(
        duration: d,
        curve: Motion.standard,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < chars.length; i++)
              AnimatedSwitcher(
                duration: d,
                switchInCurve: Motion.enter,
                switchOutCurve: Motion.exit,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.center,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, a) {
                  final incoming = child.key == ValueKey('$i${chars[i]}');
                  return ClipRect(
                    child: SlideTransition(
                      position: Tween(begin: Offset(0, incoming ? dy : -dy), end: Offset.zero).animate(a),
                      child: FadeTransition(opacity: a, child: child),
                    ),
                  );
                },
                child: Text(chars[i], key: ValueKey('$i${chars[i]}'), style: base),
              ),
          ],
        ),
      ),
    );
  }
}
