import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

/// App selection screen for split tunneling configuration.
class SplitTunnelingScreen extends StatefulWidget {
  /// Creates the split tunneling screen.
  const SplitTunnelingScreen({super.key});

  @override
  State<SplitTunnelingScreen> createState() => _SplitTunnelingScreenState();
}

class _SplitTunnelingScreenState extends State<SplitTunnelingScreen> {
  final Set<String> _excludedApps = {'com.spotify.music'};

  static const _apps = [
    ('Chrome', 'com.android.chrome', Icons.public_rounded),
    ('Slack', 'com.slack', Icons.chat_bubble_rounded),
    ('Spotify', 'com.spotify.music', Icons.music_note_rounded),
    ('Banking', 'com.nordveil.bank', Icons.account_balance_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Split Tunneling')),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: _apps.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final app = _apps[index];
          final excluded = _excludedApps.contains(app.$2);
          return Container(
            decoration: AppDimensions.surfaceDecoration(
              radius: AppDimensions.radiusLg,
            ),
            child: SwitchListTile(
              value: excluded,
              onChanged: (value) {
                setState(() {
                  if (value) {
                    _excludedApps.add(app.$2);
                  } else {
                    _excludedApps.remove(app.$2);
                  }
                });
              },
              secondary: Icon(app.$3, color: AppColors.primaryLight),
              title: Text(app.$1, style: AppTextStyles.titleLarge),
              subtitle: Text(
                excluded ? 'Bypasses NordVeil' : 'Protected by NordVeil',
                style: AppTextStyles.bodySmall,
              ),
            ),
          );
        },
      ),
    );
  }
}
