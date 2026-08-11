import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary - Fresh Green (representing agriculture/growth)
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color primarySurface = Color(0xFFE8F5E9);

  // Secondary - Warm Earth/Orange (representing harvest/farmers)
  static const Color secondary = Color(0xFFE65100);
  static const Color secondaryLight = Color(0xFFFF8A65);
  static const Color secondaryDark = Color(0xFFBF360C);
  static const Color secondarySurface = Color(0xFFFBE9E7);

  // Accent - Golden Yellow (representing prosperity/crops)
  static const Color accent = Color(0xFFF9A825);
  static const Color accentLight = Color(0xFFFFD54F);
  static const Color accentDark = Color(0xFFF57F17);

  // Neutral
  static const Color background = Color(0xFFF5F7F3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F4EE);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A1C18);
  static const Color textSecondary = Color(0xFF44483E);
  static const Color textTertiary = Color(0xFF74796D);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF43A047);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFFFA000);
  static const Color info = Color(0xFF1976D2);

  // Order Status
  static const Color orderPending = Color(0xFFFFA726);
  static const Color orderConfirmed = Color(0xFF42A5F5);
  static const Color orderProcessing = Color(0xFF7E57C2);
  static const Color orderShipped = Color(0xFF26A69A);
  static const Color orderDelivered = Color(0xFF66BB6A);
  static const Color orderCancelled = Color(0xFFEF5350);

  // Dividers & Borders
  static const Color divider = Color(0xFFE0E3DC);
  static const Color border = Color(0xFFCAD0C2);
  static const Color borderLight = Color(0xFFE8ECE4);

  // Shimmer
  static const Color shimmerBase = Color(0xFFE0E3DC);
  static const Color shimmerHighlight = Color(0xFFF5F7F3);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [Color(0xFFE65100), Color(0xFFF9A825)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
