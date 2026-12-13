import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'glass_rim_painter.dart';
import 'motion.dart';

class GlassNavItem {
  const GlassNavItem({required this.icon, required this.label, this.activeIcon});

  final IconData icon;
  final IconData? activeIcon;
  final String label;
}

/// Floating liquid-glass navigation pill with sliding indicator lens.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.height = 66,
    this.margin = const EdgeInsets.fromLTRB(14, 0, 14, 10),
    this.blur = 22,
  });

  final List<GlassNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final double height;
  final EdgeInsets margin;
  final double blur;

  static double reservedHeight(BuildContext context, {double height = 66}) =>
      height + 24 + MediaQuery.viewPaddingOf(context).bottom;

  static const List<double> _saturate = <double>[
    1.276, -0.250, -0.025, 0, 0,
    -0.074, 1.100, -0.025, 0, 0,
    -0.074, -0.250, 1.325, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(height / 2);
    final d = Motion.of(context, Motion.slow);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: margin,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.42 : 0.14),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.compose(
                outer: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                inner: const ColorFilter.matrix(_saturate),
              ),
              child: CustomPaint(
                foregroundPainter: GlassRimPainter(height / 2, dark),
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.surface.withValues(alpha: dark ? 0.62 : 0.80),
                        scheme.surface.withValues(alpha: dark ? 0.42 : 0.64),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final n = items.length;
                      final slotW = box.maxWidth / n;
                      return Stack(
                        children: [
                          AnimatedPositioned(
                            duration: d,
                            curve: Motion.overshoot,
                            left: currentIndex * slotW,
                            top: 0,
                            bottom: 0,
                            width: slotW,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular((height - 10) / 2),
                                color: scheme.primary.withValues(alpha: dark ? 0.24 : 0.14),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              for (var i = 0; i < n; i++)
                                Expanded(
                                  child: _GlassBarTile(
                                    item: items[i],
                                    selected: i == currentIndex,
                                    color: i == currentIndex
                                        ? scheme.primary
                                        : scheme.onSurface.withValues(alpha: 0.62),
                                    onTap: () {
                                      if (i != currentIndex) Haptics.selection();
                                      onTap(i);
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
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

class _GlassBarTile extends StatelessWidget {
  const _GlassBarTile({
    required this.item,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final GlassNavItem item;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = Motion.of(context, Motion.base);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  duration: d,
                  curve: Motion.overshoot,
                  scale: selected ? 1.1 : 1.0,
                  child: Icon(selected ? (item.activeIcon ?? item.icon) : item.icon, color: color, size: 22),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color,
                        fontSize: 10.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
