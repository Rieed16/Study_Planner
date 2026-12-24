import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Gradasi pastel yang senada dengan kartu "Progres hafalanmu".
class AppGradients {
  AppGradients._();

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.pastelBlue, AppColors.pastelPink],
  );

  static const LinearGradient pink = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.pastelPink, AppColors.pastelCoral],
  );

  static const LinearGradient cyan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.pastelCyan, AppColors.pastelBlue],
  );

  static const LinearGradient yellow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.pastelYellow, AppColors.pastelPink],
  );

  static const LinearGradient coral = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.pastelCoral, AppColors.pastelPink],
  );
}
