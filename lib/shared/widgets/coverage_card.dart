import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../features/insurance/domain/entities/cobertura_result.dart';

/// Card unificado de cobertura de seguro
/// Muestra el estado de cobertura con copago y ahorro
class CoverageCard extends StatelessWidget {
  final CoberturaResult resultado;
  final VoidCallback? onContinuar;
  final Function(MedicamentoAlternativo)? onSelectAlternativa;

  const CoverageCard({
    super.key,
    required this.resultado,
    this.onContinuar,
    this.onSelectAlternativa,
  });

  @override
  Widget build(BuildContext context) {
    if (resultado.estaCubierto) {
      return _CubiertaCard(
        resultado: resultado,
        onContinuar: onContinuar,
      );
    } else if (resultado.seguro != null) {
      return _NoCubiertaCard(
        resultado: resultado,
        onContinuar: onContinuar,
        onSelectAlternativa: onSelectAlternativa,
      );
    } else {
      return _SinSeguroCard(
        resultado: resultado,
        onContinuar: onContinuar,
      );
    }
  }
}

/// Card cuando el medicamento SÍ está cubierto
class _CubiertaCard extends StatelessWidget {
  final CoberturaResult resultado;
  final VoidCallback? onContinuar;

  const _CubiertaCard({
    required this.resultado,
    this.onContinuar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success, width: 2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con check
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resultado.medicamento.dci.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Cubierto por ${resultado.seguro?.nombre ?? "tu seguro"}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          // Desglose de precios
          _PrecioRow(
            label: 'Precio genérico',
            valor: resultado.precioOriginal,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          _PrecioRow(
            label:
                'Tu copago (${((1 - resultado.seguro!.porcentajeCobertura) * 100).toInt()}%)',
            valor: resultado.copago,
            color: AppColors.textPrimary,
            isBold: true,
          ),
          const SizedBox(height: 8),
          _PrecioRow(
            label: 'Seguro cubre',
            valor: resultado.montoSeguro,
            color: AppColors.success,
          ),

          const Divider(height: 24),

          // Ahorro vs marca
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Text(
                  '💰',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      children: [
                        const TextSpan(text: 'Ahorras '),
                        TextSpan(
                          text:
                              'S/${resultado.ahorroVsMarca.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                        const TextSpan(text: ' vs marca'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Botón continuar
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onContinuar,
              icon: const Icon(Icons.search),
              label: const Text('Buscar farmacias con stock'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card cuando el medicamento NO está cubierto
class _NoCubiertaCard extends StatelessWidget {
  final CoberturaResult resultado;
  final VoidCallback? onContinuar;
  final Function(MedicamentoAlternativo)? onSelectAlternativa;

  const _NoCubiertaCard({
    required this.resultado,
    this.onContinuar,
    this.onSelectAlternativa,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppColors.error.withValues(alpha: 0.5), width: 2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con X
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.cancel,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resultado.medicamento.dci.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'No cubierto por tu seguro',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Alternativas cubiertas si las hay
          if (resultado.tieneAlternativas) ...[
            const SizedBox(height: 16),
            const Text(
              'Alternativas cubiertas:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...resultado.alternativasCubiertas!.map(
              (alt) => _AlternativaItem(
                alternativa: alt,
                onTap: () => onSelectAlternativa?.call(alt),
              ),
            ),
          ],

          const Divider(height: 24),

          // Pagar de bolsillo
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Text(
                  '💰',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pagarás 100% de bolsillo: S/${resultado.precioOriginal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Botón continuar sin cobertura
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onContinuar,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Continuar sin cobertura'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Item de alternativa cubierta
class _AlternativaItem extends StatelessWidget {
  final MedicamentoAlternativo alternativa;
  final VoidCallback onTap;

  const _AlternativaItem({
    required this.alternativa,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Seleccionar ${alternativa.medicamento.nombreComercial}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppColors.success,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alternativa.medicamento.nombreComercial,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'S/${alternativa.medicamento.precioGenerico.toStringAsFixed(2)} (copago S/${alternativa.copago.toStringAsFixed(2)})',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card para usuario sin seguro
class _SinSeguroCard extends StatelessWidget {
  final CoberturaResult resultado;
  final VoidCallback? onContinuar;

  const _SinSeguroCard({
    required this.resultado,
    this.onContinuar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pago directo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Sin validación de seguro',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          // Precio a pagar
          _PrecioRow(
            label: 'Precio genérico',
            valor: resultado.copago,
            color: AppColors.textPrimary,
            isBold: true,
            isLarge: true,
          ),

          const SizedBox(height: 16),

          // Ahorro vs marca
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Text(
                  '💰',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      children: [
                        const TextSpan(text: 'Ahorras '),
                        TextSpan(
                          text:
                              'S/${resultado.ahorroVsMarca.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                        const TextSpan(text: ' vs marca'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Botón continuar
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onContinuar,
              icon: const Icon(Icons.search),
              label: const Text('Buscar farmacias con stock'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fila de precio reutilizable
class _PrecioRow extends StatelessWidget {
  final String label;
  final double valor;
  final Color color;
  final bool isBold;
  final bool isLarge;

  const _PrecioRow({
    required this.label,
    required this.valor,
    required this.color,
    this.isBold = false,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isLarge ? 16 : 14,
            color: color,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          'S/${valor.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isLarge ? 20 : 14,
            color: color,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Skeleton para loading de cobertura
class CoverageCardSkeleton extends StatelessWidget {
  const CoverageCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SkeletonBox(width: 48, height: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBox(width: 120, height: 16),
                    const SizedBox(height: 8),
                    _SkeletonBox(width: 160, height: 14),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SkeletonBox(width: double.infinity, height: 14),
          const SizedBox(height: 12),
          _SkeletonBox(width: double.infinity, height: 14),
          const SizedBox(height: 12),
          _SkeletonBox(width: double.infinity, height: 14),
          const SizedBox(height: 24),
          _SkeletonBox(width: double.infinity, height: 48),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;

  const _SkeletonBox({
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
