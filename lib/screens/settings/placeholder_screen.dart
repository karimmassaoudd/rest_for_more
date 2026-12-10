import 'package:flutter/material.dart';

/// Temporary "coming soon" page for features that aren't built yet.
///
/// Used in router.dart for the 14-day plan.
/// Delete it once that screen exists.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  /// Shown in the app bar and in the "coming soon" text.
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title – coming soon')),
    );
  }
}
