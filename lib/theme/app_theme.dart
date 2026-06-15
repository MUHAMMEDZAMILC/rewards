import 'package:flutter/material.dart';
import '../models/reward.dart';

class AppTheme {
  static const Color backgroundDark = Color(0xFF0A0A1A);
  static const Color cardBackground = Color(0xFF14142B);
  static const Color surfaceColor = Color(0xFF1E1E3A);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0CC);

  // Reward type colors
  static const Color cashGreen = Color(0xFF00E676);
  static const Color cashGreenLight = Color(0xFFB9F6CA);
  static const Color cashGreenDark = Color(0xFF00701A);
  static const Color cashGreenMid = Color(0xFF00C853);

  static const Color goldColor = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFF176);
  static const Color goldDark = Color(0xFFB8860B);
  static const Color goldMid = Color(0xFFF5A623);

  static const Color voucherBlue = Color(0xFF2979FF);
  static const Color voucherBlueLight = Color(0xFF82B1FF);
  static const Color voucherBlueDark = Color(0xFF0046CB);

  static const Color greyColor = Color(0xFF757575);
  static const Color greyLight = Color(0xFFBDBDBD);
  static const Color greyDark = Color(0xFF424242);

  static LinearGradient rewardGradient(RewardType type) {
    switch (type) {
      case RewardType.cash:
        return const LinearGradient(
          colors: [cashGreenDark, cashGreenMid, cashGreen, cashGreenLight],
          stops: [0.0, 0.3, 0.7, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case RewardType.coin:
        return const LinearGradient(
          colors: [goldDark, goldColor, goldLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case RewardType.voucher:
        return const LinearGradient(
          colors: [voucherBlueDark, voucherBlue, voucherBlueLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case RewardType.noReward:
        return const LinearGradient(
          colors: [greyDark, greyColor, greyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  static Color primaryColor(RewardType type) {
    switch (type) {
      case RewardType.cash:
        return cashGreen;
      case RewardType.coin:
        return goldColor;
      case RewardType.voucher:
        return voucherBlue;
      case RewardType.noReward:
        return greyColor;
    }
  }

  static IconData rewardIcon(RewardType type) {
    switch (type) {
      case RewardType.cash:
        return Icons.currency_rupee_rounded;
      case RewardType.coin:
        return Icons.monetization_on_rounded;
      case RewardType.voucher:
        return Icons.card_giftcard_rounded;
      case RewardType.noReward:
        return Icons.sentiment_dissatisfied_rounded;
    }
  }

  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundDark,
        colorScheme: const ColorScheme.dark(
          primary: goldColor,
          secondary: cashGreen,
          surface: surfaceColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundDark,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
          iconTheme: IconThemeData(color: textPrimary),
        ),
        fontFamily: 'SF Pro Display',
      );
}
