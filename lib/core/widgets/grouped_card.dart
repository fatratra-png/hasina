import 'package:flutter/material.dart';

/// Shadows only in light mode: in dark mode the palette's light tones would
/// glow instead of lift.
bool isLifted(ThemeData theme) => theme.brightness == Brightness.light;

/// Surface card of the redesign: radius 22 and a soft shadow made from the
/// text color, so no color value is added.
BoxDecoration cardDecoration(ThemeData theme) => BoxDecoration(
  color: theme.colorScheme.surface,
  borderRadius: BorderRadius.circular(22),
  boxShadow: [
    if (isLifted(theme)) ...[
      BoxShadow(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
      BoxShadow(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  ],
);

/// iOS-style grouped list: rows on one card, inset hairlines between them.
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children, this.indent = 16});

  final List<Widget> children;

  /// Where the hairline starts, to line up with the row text.
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(Theme.of(context)),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) Divider(indent: indent, height: 1),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
