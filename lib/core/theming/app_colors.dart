import 'package:flutter/material.dart';

class ColorsManager {
  static const Color pine = Color(0xFF103B36);
  static const Color forest = Color(0xFF15574B);
  static const Color burgundy = Color(0xFF7A2032);
  static const Color mint = Color(0xFF8DD9BF);
  static const Color ivory = Color(0xFFF7F2E9);
  static const Color danger = Color(0xFFAE4052);
  static const Color amber = Color(0xFFC78A43);
  static const Color ink = Color(0xFF182C2C);
  static const Color border = Color(0xFFDCE7E0);

  // Semantic aliases for RetenScope
  static const Color primary = pine;
  static const Color darkBlue = ink;
  static const Color gray = forest;
  static const Color lightGray = border;
  static const Color lighterGray = ivory;
  static const Color moreLightGray = Colors.white;
  static const Color red = danger;
  static const Color green = mint;
  static const Color highRisk = burgundy;
  static const Color mediumRisk = amber;
}

//i will modify this class  later
class AppColors {
  static const Color pine = ColorsManager.pine;
  static const Color forest = ColorsManager.forest;
  static const Color burgundy = ColorsManager.burgundy;
  static const Color mint = ColorsManager.mint;
  static const Color ivory = ColorsManager.ivory;
  static const Color danger = ColorsManager.danger;
  static const Color amber = ColorsManager.amber;
  static const Color ink = ColorsManager.ink;
  static const Color border = ColorsManager.border;

  static const Color primary = ColorsManager.primary;
  static const Color darkBlue = ColorsManager.darkBlue;
  static const Color gray = ColorsManager.gray;
  static const Color lightGray = ColorsManager.lightGray;
  static const Color lighterGray = ColorsManager.lighterGray;
  static const Color moreLightGray = ColorsManager.moreLightGray;
  static const Color red = ColorsManager.red;
  static const Color green = ColorsManager.green;
  static const Color highRisk = ColorsManager.highRisk;
  static const Color mediumRisk = ColorsManager.mediumRisk;
}
