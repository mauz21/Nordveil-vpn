import 'package:flutter/material.dart';

import '../../widgets/app_scaffold.dart';

/// Account management screen placeholder for profile and device settings.
class AccountScreen extends StatelessWidget {
  /// Creates the account screen.
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Account',
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Account profile, devices, and session controls.'),
      ),
    );
  }
}
