import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';
import '../../../../shared/widgets/pharmacy_card.dart';
import '../../../../shared/widgets/pharmacy_filter_chips.dart';
import '../../../scan/domain/entities/medicamento.dart';
import '../../../insurance/domain/entities/cobertura_result.dart';
import '../../domain/entities/stock_info.dart';
import '../../providers/pharmacy_provider.dart';

/// Pantalla de lista de farmacias con stock
/// User Flow 2 - Paso 2: Encontrar farmacias con el medicamento
class PharmacyListScreen extends ConsumerStatefulWidget {
  final CoberturaResult coberturaResult;

  const PharmacyListScreen({
    super.key,
    required this.coberturaResult,
  });

  @override
  ConsumerState<PharmacyListScreen> createState() => _PharmacyListScreenState();
}

class _PharmacyListScreenState extends ConsumerState<PharmacyListScreen> {
  @override
  void initState() {
    super.initState();
    // Iniciar búsqueda automáticamente
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pharmacySearchProvider.notifier).buscarFarmacias(
            widget.coberturaResult.medicamento,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(pharmacySearchProvider);
    final medicamento = widget.coberturaResult.medicamento;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Farmacias con Stock'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          // Botón de mapa (futuro)
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vista de mapa próximamente')),
              );
            },
            tooltip: 'Ver en mapa',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header con info del medicamento y copago
            _SearchHeader(
              medicamento: medicamento,
              copago: widget.coberturaResult.copago,
              estaCubierto: widget.coberturaResult.estaCubierto,
            ),

            // Estado expandiendo búsqueda
            if (searchState.status == PharmacySearchStatus.expandiendo)
              ExpandingSearchIndicator(radioKm: searchState.radioKm),

            // Resumen de resultados
            if (searchState.hasResults)
              PharmacyResultsSummary(
                totalFarmacias: searchState.farmacias.length,
                radioKm: searchState.radioKm,
              ),

            // Filtros
            if (searchState.hasResults) ...[
              const SizedBox(height: 8),
              PharmacyFilterChips(
                activeFilter: searchState.filtroActivo,
                onFilterChanged: (filter) {
                  ref
                      .read(pharmacySearchProvider.notifier)
                      .cambiarFiltro(filter);
                },
              ),
              const SizedBox(height: 8),
            ],

            // Contenido principal
            Expanded(
              child: _buildContent(searchState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(PharmacySearchState searchState) {
    // Loading
    if (searchState.isLoading && searchState.farmacias.isEmpty) {
      return _LoadingList();
    }

    // Sin resultados
    if (searchState.noResults) {
      return NoPharmaciesFound(
        onNotificarme: () => _mostrarNotificacion(context),
        onVerDelivery: () => _irADelivery(context),
      );
    }

    // Error
    if (searchState.hasError) {
      return _ErrorView(
        mensaje: searchState.errorMessage ?? 'Error desconocido',
        onReintentar: () {
          ref.read(pharmacySearchProvider.notifier).buscarFarmacias(
                widget.coberturaResult.medicamento,
              );
        },
      );
    }

    // Lista de farmacias
    return _PharmacyList(
      farmacias: searchState.farmaciasFiltradas,
      onFarmaciaTap: (stockInfo) => _verDetalleFarmacia(context, stockInfo),
      onReservar: (stockInfo) => _reservar(context, stockInfo),
      onDelivery: (stockInfo) => _pedirDelivery(context, stockInfo),
    );
  }

  void _mostrarNotificacion(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notificaciones'),
        content: const Text(
          'Te avisaremos cuando haya stock disponible cerca de ti.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notificación activada'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Activar'),
          ),
        ],
      ),
    );
  }

  void _irADelivery(BuildContext context) {
    // Navegar a opciones de delivery online
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Delivery online próximamente')),
    );
  }

  void _verDetalleFarmacia(BuildContext context, StockInfo stockInfo) {
    // Navegar a detalle de farmacia
    ref.read(farmaciaSeleccionadaProvider.notifier).state = stockInfo;
    // context.push('/pharmacy-detail');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Detalle de ${stockInfo.farmacia.nombre}')),
    );
  }

  void _reservar(BuildContext context, StockInfo stockInfo) {
    // Iniciar flujo de reserva (User Flow 3)
    context.push('/reserve', extra: stockInfo);
  }

  void _pedirDelivery(BuildContext context, StockInfo stockInfo) {
    // Iniciar flujo de delivery
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Delivery de ${stockInfo.farmacia.nombre}')),
    );
  }
}

/// Header con info del medicamento buscado
class _SearchHeader extends StatelessWidget {
  final Medicamento medicamento;
  final double copago;
  final bool estaCubierto;

  const _SearchHeader({
    required this.medicamento,
    required this.copago,
    required this.estaCubierto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Buscando',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  medicamento.dci.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${medicamento.concentracion} - ${medicamento.formaFarmaceutica}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Copago badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: estaCubierto
                  ? AppColors.successLight
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  estaCubierto ? 'Tu copago' : 'Precio',
                  style: TextStyle(
                    fontSize: 10,
                    color:
                        estaCubierto ? AppColors.success : AppColors.textMuted,
                  ),
                ),
                Text(
                  'S/${copago.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: estaCubierto
                        ? AppColors.success
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lista de farmacias
class _PharmacyList extends StatelessWidget {
  final List<StockInfo> farmacias;
  final Function(StockInfo) onFarmaciaTap;
  final Function(StockInfo) onReservar;
  final Function(StockInfo) onDelivery;

  const _PharmacyList({
    required this.farmacias,
    required this.onFarmaciaTap,
    required this.onReservar,
    required this.onDelivery,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: farmacias.length,
      itemBuilder: (context, index) {
        final stockInfo = farmacias[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PharmacyCard(
            stockInfo: stockInfo,
            onTap: () => onFarmaciaTap(stockInfo),
            onReservar: stockInfo.farmacia.aceptaReservas
                ? () => onReservar(stockInfo)
                : null,
            onDelivery: stockInfo.farmacia.tieneDelivery
                ? () => onDelivery(stockInfo)
                : null,
          ),
        );
      },
    );
  }
}

/// Lista de skeletons durante carga
class _LoadingList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: PharmacyCardSkeleton(),
        );
      },
    );
  }
}

/// Vista de error
class _ErrorView extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;

  const _ErrorView({
    required this.mensaje,
    required this.onReintentar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            const Text(
              'Error al buscar farmacias',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
