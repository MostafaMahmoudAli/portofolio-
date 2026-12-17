import 'package:flutter/material.dart';

/// Whether the route this widget sits on has finished its transition.
///
/// A video player must not be mounted while the route is still animating:
/// the flight then acquires a controller mid-transition and the frame jitters
/// or the controller leaks. Both media frames and the walkthrough panel wait
/// for this, which is why the check lives in one place.
bool routeIsSettled(ModalRoute<Object?>? route) =>
    route == null ||
    (route.isCurrent &&
        route.animation?.status == AnimationStatus.completed &&
        route.secondaryAnimation?.status == AnimationStatus.dismissed);

/// Builds [builder] only once the enclosing route has settled.
///
/// The child is not laid out or built before that, so nothing inside it can
/// acquire a controller during a transition.
class SettledRoute extends StatelessWidget {
  const SettledRoute({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([
        route?.animation,
        route?.secondaryAnimation,
      ]),
      builder: (context, _) =>
          routeIsSettled(route) ? builder(context) : const SizedBox.shrink(),
    );
  }
}
