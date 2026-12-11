import 'package:flutter/material.dart';

/// Text-only brand mark. Swap the body for the owner's logo when it is
/// provided (Phase 8); screens use this widget, never their own branding.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'HASINA',
      style: theme.textTheme.titleLarge?.copyWith(
        letterSpacing: 3,
        color: theme.colorScheme.primary,
      ),
    );
  }
}
