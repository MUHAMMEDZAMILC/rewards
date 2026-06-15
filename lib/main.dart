import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/pending_rewards_screen.dart';

void main() {
  runApp(const RewardsApp());
}

class RewardsApp extends StatelessWidget {
  const RewardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rewards',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const PendingRewardsScreen(),
    );
  }
}
