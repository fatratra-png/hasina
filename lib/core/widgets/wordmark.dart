import 'package:flutter/material.dart';

/// The owner's HASINA logo, tinted with the theme's primary color so it
/// follows light and dark mode. Screens use this widget, never their own
/// branding.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.height = 28});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'HASINA',
      image: true,
      child: Image.asset(
        'assets/logo/hasina-wordmark.png',
        height: height,
        alignment: AlignmentDirectional.centerStart,
        color: Theme.of(context).colorScheme.primary,
        excludeFromSemantics: true,
      ),
    );
  }
}
