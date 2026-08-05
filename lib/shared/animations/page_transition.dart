import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PageTransition {
  static CustomTransitionPage<T> fade<T>({
    required Widget child,
    required LocalKey key,
  }) {
    return CustomTransitionPage<T>(
      key: key,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
