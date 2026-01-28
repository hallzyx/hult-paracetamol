import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../features/scan/domain/entities/medicamento.dart';

/// Card de comparación de precios Marca vs Genérico
class PriceComparisonCard extends StatelessWidget {
  final Medicamento medicamento;
  final VoidCallback? onSelectGeneric;

  const PriceComparisonCard({
    super.key,
    required this.medicamento,
    this.onSelectGeneric,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'es_PE',
      symbol: 'S/ ',
      decimalDigits: 2,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header - Ahorro destacado
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: AppColors.successGradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.savings_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ahorras ${medicamento.porcentajeAhorro.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    currencyFormat.format(medicamento.ahorro),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Comparación de precios
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Precio Marca
                Expanded(
                  child: _PriceColumn(
                    label: 'Marca',
                    sublabel: medicamento.nombreComercial,
                    price: currencyFormat.format(medicamento.precioMarca),
                    isHighlighted: false,
                  ),
                ),
                // Divider
                Container(
                  width: 1,
                  height: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: AppColors.border,
                ),
                // Precio Genérico
                Expanded(
                  child: _PriceColumn(
                    label: 'Genérico',
                    sublabel: medicamento.dci,
                    price: currencyFormat.format(medicamento.precioGenerico),
                    isHighlighted: true,
                  ),
                ),
              ],
            ),
          ),
          // Botón de acción
          if (onSelectGeneric != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ElevatedButton(
                onPressed: onSelectGeneric,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 20),
                    SizedBox(width: 8),
                    Text('Elegir este genérico'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  final String label;
  final String sublabel;
  final String price;
  final bool isHighlighted;

  const _PriceColumn({
    required this.label,
    required this.sublabel,
    required this.price,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isHighlighted ? AppColors.success : AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          sublabel,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          price,
          style: TextStyle(
            fontSize: isHighlighted ? 24 : 20,
            fontWeight: FontWeight.w700,
            color: isHighlighted ? AppColors.success : AppColors.textSecondary,
            decoration: isHighlighted ? null : TextDecoration.lineThrough,
            decorationColor: AppColors.textMuted,
          ),
        ),
        if (isHighlighted) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Mejor precio',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
