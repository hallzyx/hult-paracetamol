import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/colors.dart';
import '../../features/pharmacy/domain/entities/stock_info.dart';
import '../../features/pharmacy/domain/entities/farmacia.dart';

/// Card de farmacia con quick actions
/// Muestra info de farmacia + stock + botones de acción rápida
class PharmacyCard extends StatelessWidget {
  final StockInfo stockInfo;
  final VoidCallback? onTap;
  final VoidCallback? onReservar;
  final VoidCallback? onDelivery;

  const PharmacyCard({
    super.key,
    required this.stockInfo,
    this.onTap,
    this.onReservar,
    this.onDelivery,
  });

  @override
  Widget build(BuildContext context) {
    final farmacia = stockInfo.farmacia;

    return Semantics(
      label:
          '${farmacia.nombre}, ${stockInfo.distanciaFormateada}, ${stockInfo.precioFormateado}',
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Nombre + Rating
                Row(
                  children: [
                    // Logo o icono de cadena
                    _FarmaciaIcon(cadena: farmacia.cadena),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            farmacia.nombre,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            farmacia.direccion,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // Rating
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            farmacia.ratingFormateado,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.warningDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Info row: Precio, Distancia, Stock
                Row(
                  children: [
                    // Precio
                    _InfoChip(
                      icon: Icons.payments_outlined,
                      label: stockInfo.precioFormateado,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    // Distancia
                    _InfoChip(
                      icon: Icons.location_on_outlined,
                      label: stockInfo.distanciaFormateada,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    // Stock status
                    _StockBadge(stockInfo: stockInfo),
                  ],
                ),

                const SizedBox(height: 8),

                // Confiabilidad y timestamp
                Row(
                  children: [
                    Icon(
                      Icons.verified,
                      size: 14,
                      color: _getConfiabilidadColor(stockInfo.confiabilidad),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${stockInfo.confiabilidad.etiqueta} ${stockInfo.tiempoDesdeVerificacion}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${farmacia.confiabilidadPorcentaje} confiabilidad',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),

                const Divider(height: 20),

                // Quick Actions
                Row(
                  children: [
                    // Llamar
                    if (farmacia.telefono != null)
                      _QuickActionButton(
                        icon: Icons.phone,
                        label: 'Llamar',
                        onTap: () => _llamar(farmacia.telefono!),
                        semanticLabel: 'Llamar a ${farmacia.nombre}',
                      ),
                    // GPS
                    _QuickActionButton(
                      icon: Icons.directions,
                      label: 'GPS',
                      onTap: () => _abrirGPS(farmacia),
                      semanticLabel: 'Navegar a ${farmacia.nombre}',
                    ),
                    // Reservar
                    if (farmacia.aceptaReservas)
                      _QuickActionButton(
                        icon: Icons.inventory_2_outlined,
                        label: 'Reservar',
                        onTap: onReservar,
                        isPrimary: true,
                        semanticLabel: 'Reservar en ${farmacia.nombre}',
                      ),
                    // Delivery
                    if (farmacia.tieneDelivery)
                      _QuickActionButton(
                        icon: Icons.delivery_dining,
                        label: 'Delivery',
                        onTap: onDelivery,
                        semanticLabel: 'Pedir delivery de ${farmacia.nombre}',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getConfiabilidadColor(StockConfiabilidad confiabilidad) {
    switch (confiabilidad) {
      case StockConfiabilidad.alta:
        return AppColors.success;
      case StockConfiabilidad.media:
        return AppColors.warning;
      case StockConfiabilidad.baja:
        return AppColors.textMuted;
    }
  }

  Future<void> _llamar(String telefono) async {
    final uri = Uri.parse('tel:$telefono');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _abrirGPS(Farmacia farmacia) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${farmacia.latitud},${farmacia.longitud}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

/// Icono de farmacia según cadena
class _FarmaciaIcon extends StatelessWidget {
  final CadenaFarmacia? cadena;

  const _FarmaciaIcon({this.cadena});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.local_pharmacy,
        color: AppColors.primary,
        size: 24,
      ),
    );
  }
}

/// Chip de información (precio, distancia)
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge de estado de stock
class _StockBadge extends StatelessWidget {
  final StockInfo stockInfo;

  const _StockBadge({required this.stockInfo});

  @override
  Widget build(BuildContext context) {
    final color = stockInfo.tieneStock ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            stockInfo.tieneStock ? Icons.check_circle : Icons.cancel,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            stockInfo.tieneStock ? 'En stock' : 'Sin stock',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón de acción rápida
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;
  final String semanticLabel;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.isPrimary = false,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: Material(
          color: isPrimary ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isPrimary ? Colors.white : AppColors.textSecondary,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: isPrimary ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Skeleton para loading de farmacia
class PharmacyCardSkeleton extends StatelessWidget {
  const PharmacyCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _SkeletonBox(width: 44, height: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SkeletonBox(width: 120, height: 16),
                      const SizedBox(height: 6),
                      _SkeletonBox(width: 180, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _SkeletonBox(width: 70, height: 24),
                const SizedBox(width: 8),
                _SkeletonBox(width: 60, height: 24),
                const SizedBox(width: 8),
                _SkeletonBox(width: 70, height: 24),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(
                4,
                (index) => Expanded(
                  child: _SkeletonBox(width: double.infinity, height: 40),
                ),
              ),
            ),
          ],
        ),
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
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
