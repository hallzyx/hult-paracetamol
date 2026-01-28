import 'package:flutter/material.dart';

/// Design System - Colores para app de medicamentos genéricos
/// Basado en UX Analysis: Healthcare Trust palette
class AppColors {
  AppColors._();

  // Primary - Azul médico (confianza, profesionalismo)
  static const Color primary = Color(0xFF0066CC);
  static const Color primaryLight = Color(0xFFE6F2FF);
  static const Color primaryDark = Color(0xFF004499);

  // Success - Verde salud (bioequivalencia certificada)
  static const Color success = Color(0xFF00AA66);
  static const Color successLight = Color(0xFFE6F9F0);
  static const Color successDark = Color(0xFF008855);

  // Warning - Amarillo (sin certificación aún)
  static const Color warning = Color(0xFFFFB800);
  static const Color warningLight = Color(0xFFFFF8E6);
  static const Color warningDark = Color(0xFFCC9200);

  // Error - Rojo (no intercambiable / problemas)
  static const Color error = Color(0xFFDC3545);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color errorDark = Color(0xFFB02A37);

  // Neutral - Grises profesionales
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFF94A3B8);

  // Backgrounds
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // Borders
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);

  // Semáforo de Bioequivalencia
  static const Color semaforoVerde = Color(0xFF10B981);
  static const Color semaforoAmarillo = Color(0xFFF59E0B);
  static const Color semaforoRojo = Color(0xFFEF4444);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0066CC), Color(0xFF0052A3)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00AA66), Color(0xFF008855)],
  );
}
