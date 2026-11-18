import 'package:flutter/material.dart';

/// Central 3-Tier Design Token Architecture for MLM Buddy
/// Tier 1: Primitive Tokens (Raw Hex Values)
/// Tier 2: Semantic Tokens (Purpose Aliases)
/// Tier 3: Component Tokens (Component-Specific Tokens)
class AppColors {
  AppColors._();

  // Tier 1: Primitive Colors
  static const Color indigo900 = Color(0xFF1E1B4B);
  static const Color indigo800 = Color(0xFF282566);
  static const Color indigo700 = Color(0xFF3730A3);
  static const Color indigo600 = Color(0xFF4F46E5);
  static const Color indigo500 = Color(0xFF6366F1);
  static const Color indigo100 = Color(0xFFE0E7FF);
  static const Color indigo50 = Color(0xFFEEF2FF);

  static const Color slate950 = Color(0xFF020617);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50 = Color(0xFFF8FAFC);

  static const Color emerald900 = Color(0xFF064E3B);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald500 = Color(0xFF10B981);
  static const Color emerald400 = Color(0xFF34D399);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald50 = Color(0xFFECFDF5);

  static const Color amber600 = Color(0xFFD97706);
  static const Color amber500 = Color(0xFFF59E0B);
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber50 = Color(0xFFFFFBEB);

  static const Color rose600 = Color(0xFFE11D48);
  static const Color rose500 = Color(0xFFF43F5E);
  static const Color rose100 = Color(0xFFFFE4E6);
  static const Color rose50 = Color(0xFFFFF1F2);

  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue50 = Color(0xFFEFF6FF);

  // Tier 2: Semantic Tokens
  static const Color primary = indigo600;
  static const Color primaryDark = indigo700;
  static const Color primaryLight = indigo500;
  static const Color primaryContainer = indigo50;
  static const Color onPrimaryContainer = indigo800;

  static const Color secondary = emerald500;
  static const Color secondaryContainer = emerald50;
  static const Color onSecondaryContainer = emerald600;

  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = slate900;
  static const Color surfaceContainerDark = slate900;
  static const Color backgroundLight = slate50;
  static const Color backgroundDark = slate950;

  static const Color textPrimaryLight = slate900;
  static const Color textSecondaryLight = slate600;
  static const Color textMutedLight = slate400;

  static const Color textPrimaryDark = Colors.white;
  static const Color textSecondaryDark = slate400;
  static const Color textMutedDark = slate600;

  static const Color borderLight = slate200;
  static const Color borderDark = slate800;

  // Domain Lead Warmth Tokens
  static const Color hotLead = rose500;
  static const Color hotLeadContainer = rose50;
  static const Color onHotLead = rose600;

  static const Color warmLead = amber500;
  static const Color warmLeadContainer = amber50;
  static const Color onWarmLead = amber600;

  static const Color coldLead = blue500;
  static const Color coldLeadContainer = blue50;
  static const Color onColdLead = blue600;

  // Domain Pipeline Stage Tokens
  static const Color stageShare = blue500;
  static const Color stageFollowUp = amber500;
  static const Color stageConvert = emerald500;
  static const Color stageRepurchase = indigo600;

  // Channels
  static const Color whatsApp = Color(0xFF25D366);
  static const Color whatsAppContainer = Color(0xFFDCF8C6);
  static const Color whatsAppDark = Color(0xFF075E54);

  static const Color instagram = Color(0xFFE4405F);
  static const Color zoom = Color(0xFF2D8CFF);
}
