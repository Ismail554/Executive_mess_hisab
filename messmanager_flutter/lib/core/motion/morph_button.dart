import 'package:material_ui/material_ui.dart';
import 'motion.dart';

enum ActionStatus { idle, loading, success, failure }

/// Subtle spring-like press feedback + light haptic for tappable cards & rows.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scaleTo = 0.975,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleTo;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    final d = Motion.of(context, Motion.instant);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        if (widget.haptic) Haptics.tap();
        widget.onTap?.call();
      },
      child: AnimatedScale(
        scale: _down && !Motion.reduced(context) ? widget.scaleTo : 1.0,
        duration: d,
        curve: Motion.standard,
        child: widget.child,
      ),
    );
  }
}

/// Morphing CTA button transitioning smoothly across idle/loading/success/failure.
class MorphButton extends StatelessWidget {
  const MorphButton({
    super.key,
    required this.label,
    required this.status,
    required this.onPressed,
    this.icon,
    this.height = 48,
  });

  final String label;
  final ActionStatus status;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final d = Motion.of(context, Motion.base);
    final isLoading = status == ActionStatus.loading;
    final bg = switch (status) {
      ActionStatus.success => scheme.primary,
      ActionStatus.failure => scheme.error,
      _ => onPressed == null ? scheme.onSurface.withValues(alpha: 0.12) : scheme.primary,
    };
    final fg = onPressed == null && status == ActionStatus.idle
        ? scheme.onSurface.withValues(alpha: 0.38)
        : scheme.onPrimary;

    return LayoutBuilder(
      builder: (context, box) {
        final targetWidth = isLoading ? height : box.maxWidth;
        final content = switch (status) {
          ActionStatus.loading => SizedBox(
              key: const ValueKey('loading'),
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            ),
          ActionStatus.success => Icon(Icons.check_rounded, key: const ValueKey('ok'), color: fg),
          ActionStatus.failure => Icon(Icons.close_rounded, key: const ValueKey('err'), color: fg),
          ActionStatus.idle => Row(
              key: const ValueKey('idle'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
                  ),
                ),
              ],
            ),
        };

        return Center(
          child: AnimatedContainer(
            duration: d,
            curve: Motion.standard,
            width: targetWidth,
            height: height,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(height / 2)),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(height / 2),
                onTap: isLoading
                    ? null
                    : () {
                        if (onPressed != null) Haptics.tap();
                        onPressed?.call();
                      },
                child: Center(
                  child: AnimatedSwitcher(duration: Motion.of(context, Motion.fast), child: content),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
