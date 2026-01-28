import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genericos_app/core/constants/colors.dart';
import 'package:genericos_app/features/history/providers/history_provider.dart';

/// Pantalla de Historial de búsquedas, reservas y validaciones
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Historial'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Búsquedas'),
              Tab(text: 'Reservas'),
              Tab(text: 'Validaciones'),
            ],
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
          ),
        ),
        body: TabBarView(
          children: [
            _BusquedasTab(),
            _ReservasTab(),
            _ValidacionesTab(),
          ],
        ),
      ),
    );
  }
}

/// Tab de búsquedas
class _BusquedasTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busquedas = ref.watch(searchHistoryProvider);

    if (busquedas.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.search,
        title: 'Sin búsquedas recientes',
        subtitle: 'Tus búsquedas de medicamentos aparecerán aquí',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: busquedas.length,
      itemBuilder: (context, index) {
        final item = busquedas[index];
        return _SearchHistoryCard(item: item);
      },
    );
  }
}

/// Tab de reservas
class _ReservasTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservas = ref.watch(reserveHistoryProvider);

    if (reservas.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.receipt_long,
        title: 'Sin reservas',
        subtitle: 'Cuando reserves medicamentos en farmacias, aparecerán aquí',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reservas.length,
      itemBuilder: (context, index) {
        final item = reservas[index];
        return _ReserveHistoryCard(item: item);
      },
    );
  }
}

/// Tab de validaciones
class _ValidacionesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final validaciones = ref.watch(validationHistoryProvider);

    if (validaciones.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.verified_user,
        title: 'Sin validaciones',
        subtitle: 'Tus validaciones de compra aparecerán aquí',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: validaciones.length,
      itemBuilder: (context, index) {
        final item = validaciones[index];
        return _ValidationHistoryCard(item: item);
      },
    );
  }
}

Widget _buildEmptyState(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: AppColors.textMuted),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

/// Card de historial de búsqueda
class _SearchHistoryCard extends StatelessWidget {
  final SearchHistoryItem item;

  const _SearchHistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.medication,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.nombre} ${item.concentracion}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.formaFarmaceutica,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                ],
              ),
            ),
            Text(
              _formatDate(item.fecha),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card de historial de reserva
class _ReserveHistoryCard extends StatelessWidget {
  final ReserveHistoryItem item;

  const _ReserveHistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final estadoColor = _getEstadoColor(item.estado);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: estadoColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.receipt_long,
                    color: estadoColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.medicamentoNombre,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.farmaciaNombre} - ${item.farmaciaDistrito}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: estadoColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getEstadoText(item.estado),
                    style: TextStyle(
                      color: estadoColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  'S/ ${item.precio.toStringAsFixed(2)} x ${item.cantidad}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _formatDate(item.fecha),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'completada':
        return AppColors.success;
      case 'cancelada':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  String _getEstadoText(String estado) {
    switch (estado) {
      case 'completada':
        return 'Completada';
      case 'cancelada':
        return 'Cancelada';
      default:
        return 'Pendiente';
    }
  }
}

/// Card de historial de validación
class _ValidationHistoryCard extends StatelessWidget {
  final ValidationHistoryItem item;

  const _ValidationHistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final statusColor = item.exitosa ? AppColors.success : AppColors.error;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.exitosa ? Icons.verified : Icons.warning,
                    color: statusColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.medicamentoNombre,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.farmaciaNombre,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.exitosa ? 'Exitosa' : 'Con problemas',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (item.reportoProblema) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.flag,
                                size: 12, color: AppColors.warning),
                            SizedBox(width: 4),
                            Text(
                              'Reportado',
                              style: TextStyle(
                                color: AppColors.warning,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.stars, size: 16, color: AppColors.warning),
                    const SizedBox(width: 4),
                    Text(
                      '+${item.puntosGanados} pts',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _formatDate(item.fecha),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Formatea la fecha de forma relativa
String _formatDate(DateTime fecha) {
  final ahora = DateTime.now();
  final diferencia = ahora.difference(fecha);

  if (diferencia.inMinutes < 60) {
    return 'Hace ${diferencia.inMinutes} min';
  } else if (diferencia.inHours < 24) {
    return 'Hace ${diferencia.inHours}h';
  } else if (diferencia.inDays < 7) {
    return 'Hace ${diferencia.inDays} días';
  } else {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }
}
