import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Prototype stand-in for a tab that is not built yet.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            AppLocalizations.of(context).placeholderScreen,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
