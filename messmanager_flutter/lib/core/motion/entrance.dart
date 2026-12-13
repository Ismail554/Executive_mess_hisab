import 'dart:async';
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'motion.dart';

/// Staggered one-shot fade + slide entrance respecting OS reduced-motion.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 16),
    this.scaleFrom = 1,
    this.duration = Motion.slow,
    this.curve = Motion.enter,
    this.maxStaggered = 8,
    this.enabled = true,
  });

  final Widget child;
  final int index;
  final Duration delay;
  final Offset offset;
  final double scaleFrom;
  final Duration duration;
  final Curve curve;
  final int maxStaggered;
  final bool enabled;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  late final CurvedAnimation _t = CurvedAnimation(parent: _c, curve: widget.curve);
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.enabled || Motion.reduced(context)) {
      _c.value = 1;
      return;
    }
    final i = widget.index.clamp(0, widget.maxStaggered);
    final wait = widget.delay + Motion.staggerStep * i;
    if (wait == Duration.zero) {
      unawaited(_c.forward());
    } else {
      _timer = Timer(wait, () {
        if (mounted) unawaited(_c.forward());
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _t.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final t = _t.value;
        final inv = 1 - t;
        final translated = Transform.translate(
          offset: widget.offset * inv,
          child: widget.scaleFrom == 1
              ? child
              : Transform.scale(scale: lerpDouble(widget.scaleFrom, 1, t)!, child: child),
        );
        return Opacity(opacity: t.clamp(0.0, 1.0), child: translated);
      },
    );
  }
}

/// Cross-fades and softly slides between views whenever [stateKey] changes.
class StateSwitcher extends StatelessWidget {
  const StateSwitcher({
    super.key,
    required this.stateKey,
    required this.child,
    this.duration = Motion.base,
    this.slide = const Offset(0, 0.03),
    this.alignment = Alignment.topCenter,
    this.animateSize = false,
  });

  final Object stateKey;
  final Widget child;
  final Duration duration;
  final Offset slide;
  final Alignment alignment;
  final bool animateSize;

  @override
  Widget build(BuildContext context) {
    final d = Motion.of(context, duration);
    final switcher = AnimatedSwitcher(
      duration: d,
      reverseDuration: Duration(milliseconds: (d.inMilliseconds * 0.6).round().clamp(1, 500)),
      switchInCurve: Motion.enter,
      switchOutCurve: Motion.exit,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: slide, end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(stateKey), child: child),
    );
    if (!animateSize) return switcher;
    return AnimatedSize(
      duration: d,
      curve: Motion.standard,
      alignment: Alignment.topCenter,
      child: switcher,
    );
  }
}
