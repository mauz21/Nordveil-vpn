import 'package:flutter/material.dart';

/// Simple app scaffold used by lightweight secondary screens.
class AppScaffold extends StatelessWidget {
  /// Creates a scaffold with an app bar [title] and [body].
  const AppScaffold({
    required this.title,
    required this.body,
    super.key,
    this.actions,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: SafeArea(child: body),
    );
  }
}
