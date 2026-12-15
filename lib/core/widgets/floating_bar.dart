import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'grouped_card.dart';

/// Space a scrolling list leaves at its end so the floating bar never
/// covers the last line (bar height plus its margin).
const floatingBarClearance = 100.0;

/// Translucent, blurred pill floating above the tab bar. Place it in a
/// [Stack] with [Positioned] (`left: 16, right: 16`, bottom above the
/// MediaQuery bottom padding).
class FloatingBar extends StatelessWidget {
  const FloatingBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final radius = BorderRadius.circular(34);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (isLifted(theme))
            BoxShadow(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.82),
              borderRadius: radius,
              border: Border.all(color: colors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
