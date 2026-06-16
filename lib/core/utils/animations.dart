import 'package:flutter/material.dart';

class AppAnimations {
  // Fade + slide up
  static Widget fadeSlideUp({
    required Widget child,
    required AnimationController controller,
    double offsetY = 30,
    Duration delay = Duration.zero,
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final curved = CurvedAnimation(
          parent: controller,
          curve: Interval(
            delay.inMilliseconds / controller.duration!.inMilliseconds,
            1.0,
            curve: Curves.easeOutCubic,
          ),
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, offsetY / 100),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  // Staggered item for lists
  static Widget staggeredItem({
    required Widget child,
    required AnimationController controller,
    required int index,
    int totalItems = 10,
  }) {
    final start = (index / totalItems).clamp(0.0, 0.8);
    final end = (start + 0.4).clamp(0.0, 1.0);

    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
