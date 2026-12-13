import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'motion.dart';

/// Semantic route transitions for GoRouter and imperative pushes.
enum AppTransition { fadeThrough, sharedAxisX, sharedAxisY }

/// Builds a [CustomTransitionPage] honoring reduced-motion accessibility.
CustomTransitionPage<T> buildMotionPage<T>({
  required LocalKey key,
  required Widget child,
  AppTransition transition = AppTransition.fadeThrough,
}) {
  return CustomTransitionPage<T>(
    key: key,
    transitionDuration: Motion.page,
    reverseTransitionDuration: Motion.base,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (Motion.reduced(context)) return child;
      return _MotionTransitionBody(
        transition: transition,
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      );
    },
  );
}

class _MotionTransitionBody extends StatelessWidget {
  const _MotionTransitionBody({
    required this.transition,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final AppTransition transition;
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final enter = CurvedAnimation(parent: animation, curve: Motion.enter, reverseCurve: Motion.exit);
    final exit = CurvedAnimation(parent: secondaryAnimation, curve: Motion.standard);

    return switch (transition) {
      AppTransition.fadeThrough => FadeTransition(
          opacity: Tween<double>(begin: 1, end: 0).animate(exit),
          child: FadeTransition(
            opacity: enter,
            child: ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1).animate(enter), child: child),
          ),
        ),
      AppTransition.sharedAxisX => SlideTransition(
          position: Tween<Offset>(begin: Offset.zero, end: const Offset(-0.08, 0)).animate(exit),
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.18, 0), end: Offset.zero).animate(enter),
            child: FadeTransition(opacity: enter, child: child),
          ),
        ),
      AppTransition.sharedAxisY => SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(enter),
          child: FadeTransition(opacity: enter, child: child),
        ),
    };
  }
}

/// Consistent platform page transition theme.
abstract final class AppPageTransitions {
  static PageTransitionsTheme theme() => const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      );
}

/// Rounded modal bottom sheet with drag handle and [Motion.page] timing.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    showDragHandle: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: builder,
  );
}
