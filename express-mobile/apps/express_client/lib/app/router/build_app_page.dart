import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Page go_router animée avec la transition Express.
CustomTransitionPage<void> buildAppPage({
  required GoRouterState state,
  required Widget child,
}) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: AppDurations.page,
  reverseTransitionDuration: AppDurations.page,
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      AppPageTransitions.build(context, animation, secondaryAnimation, child),
);
