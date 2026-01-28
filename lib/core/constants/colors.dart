import 'package:flutter/material.dart';

/// Design System - Colores para app de medicina y salud
/// Paleta profesional basada en Healthcare Trust + Medical Standards
class AppColors {
  AppColors._();

  // ============================================
  // COLORES PRIMARIOS - Azul Médico
  // Transmite confianza, profesionalismo, salud
  // ============================================
  static const Color primary = Color(0xFF0077B6); // Azul médico principal
  static const Color primaryLight = Color(0xFFE3F2FD);
  static const Color primaryLighter = Color(0xFFBBDEFB);
  static const Color primaryDark = Color(0xFF005A8C);
  static const Color primaryDarker = Color(0xFF003D5C);

  // ============================================
  // COLORES SECUNDARIOS - Verde Salud
  // Bioequivalencia, bienestar, aprobado
  // ============================================
  static const Color secondary = Color(0xFF2E7D32); // Verde salud
  static const Color secondaryLight = Color(0xFFE8F5E9);
  static const Color secondaryLighter = Color(0xFFC8E6C9);
  static const Color secondaryDark = Color(0xFF1B5E20);
  static const Color secondaryDarker = Color(0xFF003300);

  // ============================================
  // COLORES DE ACENTO - Coral/Naranja
  // Urgencia, alertas importantes
  // ============================================
  static const Color accent = Color(0xFFFF7043); // Coral médico
  static const Color accentLight = Color(0xFFFBE9E7);
  static const Color accentDark = Color(0xFFE64A19);

  // ============================================
  // COLORES DE ESTADO - Semáforo Médico
  // ============================================
  // Verde: Bioequivalente, aprobado, disponible
  static const Color statusApproved = Color(0xFF4CAF50);
  static const Color statusApprovedLight = Color(0xFFE8F5E9);
  static const Color statusApprovedDark = Color(0xFF2E7D32);

  // Amarillo: Pendiente, precaución, información
  static const Color statusPending = Color(0xFFFFC107);
  static const Color statusPendingLight = Color(0xFFFFF8E1);
  static const Color statusPendingDark = Color(0xFFFFA000);

  // Rojo: No disponible, contraindicación, error
  static const Color statusCritical = Color(0xFFE53935);
  static const Color statusCriticalLight = Color(0xFFFFEBEE);
  static const Color statusCriticalDark = Color(0xFFC62828);

  // Azul: Información, referencia
  static const Color statusInfo = Color(0xFF2196F3);
  static const Color statusInfoLight = Color(0xFFE3F2FD);
  static const Color statusInfoDark = Color(0xFF1565C0);

  // ============================================
  // COLORES DE TEXTO - Jerarquía tipográfica
  // ============================================
  static const Color textPrimary = Color(0xFF1A1A2E); // Negro suave
  static const Color textSecondary = Color(0xFF4A4A68);
  static const Color textTertiary = Color(0xFF6B6B8A);
  static const Color textMuted = Color(0xFF9E9EB3);
  static const Color textDisabled = Color(0xFFC5C5D0);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // ============================================
  // COLORES DE FONDO - Superficies
  // ============================================
  static const Color background = Color(0xFFF8FAFB); // Gris muy claro
  static const Color backgroundAlt = Color(0xFFF0F4F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color surfaceOverlay = Color(0xFF1A1A2E);

  // ============================================
  // COLORES DE BORDES Y DIVISIONES
  // ============================================
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color borderDark = Color(0xFFCBD5E1);
  static const Color divider = Color(0xFFE2E8F0);

  // ============================================
  // COLORES ESPECÍFICOS DE MEDICAMENTOS
  // ============================================
  // Tipos de medicamento
  static const Color medGeneric = Color(0xFF0077B6); // Genérico - azul
  static const Color medBrand = Color(0xFF7B1FA2); // De marca - púrpura
  static const Color medControlled = Color(0xFFD32F2F); // Controlado - rojo
  static const Color medOTC = Color(0xFF388E3C); // Venta libre - verde

  // Formas farmacéuticas
  static const Color formTablet = Color(0xFF5C6BC0); // Tableta
  static const Color formCapsule = Color(0xFF26A69A); // Cápsula
  static const Color formSyrup = Color(0xFFEC407A); // Jarabe
  static const Color formInjection = Color(0xFF42A5F5); // Inyección
  static const Color formCream = Color(0xFFFFCA28); // Crema

  // ============================================
  // COLORES DE LA INTERFAZ
  // ============================================
  // Badges y etiquetas
  static const Color badgeSuccess = Color(0xFFE8F5E9);
  static const Color badgeSuccessText = Color(0xFF2E7D32);
  static const Color badgeWarning = Color(0xFFFFF8E1);
  static const Color badgeWarningText = Color(0xFFF57F17);
  static const Color badgeError = Color(0xFFFFEBEE);
  static const Color badgeErrorText = Color(0xFFC62828);
  static const Color badgeInfo = Color(0xFFE3F2FD);
  static const Color badgeInfoText = Color(0xFF1565C0);

  // Iconos por contexto
  static const Color iconPrimary = Color(0xFF1A1A2E);
  static const Color iconSecondary = Color(0xFF6B6B8A);
  static const Color iconSuccess = Color(0xFF4CAF50);
  static const Color iconWarning = Color(0xFFFFC107);
  static const Color iconError = Color(0xFFE53935);
  static const Color iconInfo = Color(0xFF2196F3);

  // ============================================
  // GRADIENTES
  // ============================================
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0077B6), Color(0xFF005A8C)],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7043), Color(0xFFE64A19)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
  );

  static const LinearGradient medicalCrossGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0077B6), Color(0xFF00B4D8)],
  );

  // ============================================
  // SOMBRAS
  // ============================================
  static const Color shadowSmall = Color(0x1A000000);
  static const Color shadowMedium = Color(0x26000000);
  static const Color shadowLarge = Color(0x33000000);

  // ============================================
  // COLORES DE ESTADO DE RESERVA
  // ============================================
  static const Color reservePending = Color(0xFFFFC107);
  static const Color reserveConfirmed = Color(0xFF4CAF50);
  static const Color reserveReady = Color(0xFF2196F3);
  static const Color reserveCancelled = Color(0xFFE53935);

  // ============================================
  // COLORES DE SEGURO/COBERTURA
  // ============================================
  static const Color coverageFull = Color(0xFF4CAF50); // Cobertura total
  static const Color coveragePartial = Color(0xFFFFC107); // Cobertura parcial
  static const Color coverageNone = Color(0xFFE53935); // Sin cobertura
  static const Color coveragePending = Color(
    0xFF9E9E9E,
  ); // Pendiente de verificación

  // ============================================
  // COLORES DE COMPATIBILIDAD (Aliases)
  // Para compatibilidad con código existente
  // ============================================
  // Success (alias de secondary)
  static const Color success = secondary;
  static const Color successLight = secondaryLight;
  static const Color successLighter = secondaryLighter;
  static const Color successDark = secondaryDark;
  static const Color successDarker = secondaryDarker;

  // Warning (alias de statusPending)
  static const Color warning = statusPending;
  static const Color warningLight = statusPendingLight;
  static const Color warningDark = statusPendingDark;

  // Error (alias de statusCritical)
  static const Color error = statusCritical;
  static const Color errorLight = statusCriticalLight;
  static const Color errorDark = statusCriticalDark;

  // Semáforo de Bioequivalencia
  static const Color semaforoVerde = statusApproved;
  static const Color semaforoAmarillo = statusPending;
  static const Color semaforoRojo = statusCritical;
}
