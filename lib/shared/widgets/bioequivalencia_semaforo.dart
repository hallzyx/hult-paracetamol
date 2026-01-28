import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../features/scan/domain/entities/medicamento.dart';

/// Widget del semáforo de bioequivalencia
/// Muestra el estado de certificación del medicamento
class BioequivalenciaSemaforo extends StatelessWidget {
  final BioequivalenciaStatus status;
  final bool expanded;
  final VoidCallback? onTap;

  const BioequivalenciaSemaforo({
    super.key,
    required this.status,
    this.expanded = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _getAccessibilityLabel(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: EdgeInsets.all(expanded ? 16 : 12),
          decoration: BoxDecoration(
            color: _backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              _buildIndicator(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      status.titulo,
                      style: TextStyle(
                        fontSize: expanded ? 16 : 14,
                        fontWeight: FontWeight.w600,
                        color: _textColor,
                      ),
                    ),
                    if (expanded) ...[
                      const SizedBox(height: 4),
                      Text(
                        status.descripcion,
                        style: TextStyle(
                          fontSize: 12,
                          color: _textColor.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  color: _textColor.withValues(alpha: 0.6),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator() {
    return Container(
      width: expanded ? 16 : 12,
      height: expanded ? 16 : 12,
      decoration: BoxDecoration(
        color: _indicatorColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _indicatorColor.withValues(alpha: 0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  Color get _indicatorColor {
    switch (status) {
      case BioequivalenciaStatus.certificado:
        return AppColors.semaforoVerde;
      case BioequivalenciaStatus.sinCertificacion:
        return AppColors.semaforoAmarillo;
      case BioequivalenciaStatus.noGenerico:
        return AppColors.semaforoRojo;
    }
  }

  Color get _backgroundColor {
    switch (status) {
      case BioequivalenciaStatus.certificado:
        return AppColors.successLight;
      case BioequivalenciaStatus.sinCertificacion:
        return AppColors.warningLight;
      case BioequivalenciaStatus.noGenerico:
        return AppColors.errorLight;
    }
  }

  Color get _borderColor {
    switch (status) {
      case BioequivalenciaStatus.certificado:
        return AppColors.semaforoVerde.withValues(alpha: 0.3);
      case BioequivalenciaStatus.sinCertificacion:
        return AppColors.semaforoAmarillo.withValues(alpha: 0.3);
      case BioequivalenciaStatus.noGenerico:
        return AppColors.semaforoRojo.withValues(alpha: 0.3);
    }
  }

  Color get _textColor {
    switch (status) {
      case BioequivalenciaStatus.certificado:
        return AppColors.successDark;
      case BioequivalenciaStatus.sinCertificacion:
        return AppColors.warningDark;
      case BioequivalenciaStatus.noGenerico:
        return AppColors.errorDark;
    }
  }

  String _getAccessibilityLabel() {
    switch (status) {
      case BioequivalenciaStatus.certificado:
        return 'Semáforo verde: medicamento bioequivalente certificado por DIGEMID';
      case BioequivalenciaStatus.sinCertificacion:
        return 'Semáforo amarillo: genérico legal sin certificación de bioequivalencia';
      case BioequivalenciaStatus.noGenerico:
        return 'Semáforo rojo: no es medicamento genérico intercambiable';
    }
  }
}
