import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:genericos_app/core/constants/colors.dart';
import 'package:genericos_app/features/scan/domain/entities/medicamento.dart';

/// Provider para el texto de búsqueda
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Provider para resultados de búsqueda (mock)
final searchResultsProvider = Provider<List<Medicamento>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  if (query.isEmpty || query.length < 2) return [];

  // Mock de resultados - en producción vendría de API
  final allMeds = [
    const Medicamento(
      id: '1',
      dci: 'Losartán',
      nombreComercial: 'Cozaar',
      concentracion: '50mg',
      formaFarmaceutica: 'Tableta',
      precioMarca: 95.00,
      precioGenerico: 12.50,
      bioequivalencia: BioequivalenciaStatus.certificado,
      enListado434: true,
    ),
    const Medicamento(
      id: '2',
      dci: 'Omeprazol',
      nombreComercial: 'Prilosec',
      concentracion: '20mg',
      formaFarmaceutica: 'Cápsula',
      precioMarca: 45.00,
      precioGenerico: 8.50,
      bioequivalencia: BioequivalenciaStatus.certificado,
      enListado434: true,
    ),
    const Medicamento(
      id: '3',
      dci: 'Metformina',
      nombreComercial: 'Glucophage',
      concentracion: '850mg',
      formaFarmaceutica: 'Tableta',
      precioMarca: 65.00,
      precioGenerico: 15.00,
      bioequivalencia: BioequivalenciaStatus.certificado,
      enListado434: true,
    ),
    const Medicamento(
      id: '4',
      dci: 'Atorvastatina',
      nombreComercial: 'Lipitor',
      concentracion: '20mg',
      formaFarmaceutica: 'Tableta',
      precioMarca: 120.00,
      precioGenerico: 25.00,
      bioequivalencia: BioequivalenciaStatus.sinCertificacion,
      enListado434: true,
    ),
    const Medicamento(
      id: '5',
      dci: 'Amlodipino',
      nombreComercial: 'Norvasc',
      concentracion: '10mg',
      formaFarmaceutica: 'Tableta',
      precioMarca: 85.00,
      precioGenerico: 18.00,
      bioequivalencia: BioequivalenciaStatus.certificado,
      enListado434: true,
    ),
    const Medicamento(
      id: '6',
      dci: 'Paracetamol',
      nombreComercial: 'Panadol',
      concentracion: '500mg',
      formaFarmaceutica: 'Tableta',
      precioMarca: 15.00,
      precioGenerico: 3.50,
      bioequivalencia: BioequivalenciaStatus.certificado,
      enListado434: true,
    ),
  ];

  return allMeds.where((med) {
    return med.dci.toLowerCase().contains(query) ||
        med.nombreComercial.toLowerCase().contains(query);
  }).toList();
});

/// Pantalla de Búsqueda de medicamentos
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          decoration: const InputDecoration(
            hintText: 'Buscar medicamento...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: AppColors.textMuted),
          ),
          style: Theme.of(context).textTheme.bodyLarge,
          onChanged: (value) {
            ref.read(searchQueryProvider.notifier).state = value;
          },
        ),
        actions: [
          if (query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                ref.read(searchQueryProvider.notifier).state = '';
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Filtros rápidos
          _buildQuickFilters(),
          // Resultados
          Expanded(
            child: query.isEmpty
                ? _buildEmptyState()
                : results.isEmpty
                    ? _buildNoResults(query)
                    : _buildResults(results),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChip(
              label: 'Bioequivalente',
              icon: Icons.verified,
              color: AppColors.success,
              onTap: () {},
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'En listado 434',
              icon: Icons.list_alt,
              color: AppColors.primary,
              onTap: () {},
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Menor precio',
              icon: Icons.arrow_downward,
              color: AppColors.warning,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.search,
            size: 64,
            color: AppColors.textMuted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Busca tu medicamento',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ingresa el nombre del medicamento o principio activo',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          // Búsquedas recientes o sugeridas
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Búsquedas populares',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SuggestionChip(
                  label: 'Losartán', onTap: () => _search('Losartán')),
              _SuggestionChip(
                  label: 'Omeprazol', onTap: () => _search('Omeprazol')),
              _SuggestionChip(
                  label: 'Metformina', onTap: () => _search('Metformina')),
              _SuggestionChip(
                  label: 'Paracetamol', onTap: () => _search('Paracetamol')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(String query) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.search_off,
            size: 64,
            color: AppColors.textMuted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Sin resultados',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'No encontramos medicamentos con "$query"',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => context.push('/scan'),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Escanear receta'),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<Medicamento> results) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final med = results[index];
        return _MedicamentoCard(
          medicamento: med,
          onTap: () => context.push('/coverage', extra: med),
        );
      },
    );
  }

  void _search(String query) {
    _searchController.text = query;
    ref.read(searchQueryProvider.notifier).state = query;
  }
}

/// Chip de filtro
class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip de sugerencia
class _SuggestionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SuggestionChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

/// Card de resultado de medicamento
class _MedicamentoCard extends StatelessWidget {
  final Medicamento medicamento;
  final VoidCallback onTap;

  const _MedicamentoCard({required this.medicamento, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Semáforo de bioequivalencia
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getBioColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getBioIcon(),
                  color: _getBioColor(),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              // Info del medicamento
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            medicamento.dci,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (medicamento.enListado434)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              '434',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${medicamento.concentracion} - ${medicamento.formaFarmaceutica}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Marca: S/${medicamento.precioMarca.toStringAsFixed(2)}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textMuted,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Genérico: S/${medicamento.precioGenerico.toStringAsFixed(2)}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Ahorro
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Ahorra',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                  Text(
                    '${medicamento.porcentajeAhorro.toInt()}%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Color _getBioColor() {
    switch (medicamento.bioequivalencia) {
      case BioequivalenciaStatus.certificado:
        return AppColors.semaforoVerde;
      case BioequivalenciaStatus.sinCertificacion:
        return AppColors.semaforoAmarillo;
      case BioequivalenciaStatus.noGenerico:
        return AppColors.semaforoRojo;
    }
  }

  IconData _getBioIcon() {
    switch (medicamento.bioequivalencia) {
      case BioequivalenciaStatus.certificado:
        return Icons.verified;
      case BioequivalenciaStatus.sinCertificacion:
        return Icons.help_outline;
      case BioequivalenciaStatus.noGenerico:
        return Icons.warning;
    }
  }
}
