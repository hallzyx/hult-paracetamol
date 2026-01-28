import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';
import '../../../../shared/widgets/coverage_card.dart';
import '../../../../shared/widgets/bioequivalencia_semaforo.dart';
import '../../../scan/domain/entities/medicamento.dart';
import '../../domain/entities/cobertura_result.dart';
import '../../domain/entities/seguro.dart';
import '../../providers/insurance_provider.dart';

/// Pantalla de verificación de cobertura de seguro
/// User Flow 2 - Paso 1: Verificar si el medicamento está cubierto
class CoverageScreen extends ConsumerStatefulWidget {
  final Medicamento medicamento;

  const CoverageScreen({
    super.key,
    required this.medicamento,
  });

  @override
  ConsumerState<CoverageScreen> createState() => _CoverageScreenState();
}

class _CoverageScreenState extends ConsumerState<CoverageScreen> {
  @override
  void initState() {
    super.initState();
    // Iniciar verificación automáticamente
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(coberturaProvider.notifier)
          .verificarCobertura(widget.medicamento);
    });
  }

  @override
  Widget build(BuildContext context) {
    final coberturaState = ref.watch(coberturaProvider);
    final tieneSeguro = ref.watch(tieneSeguroProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Verificar Cobertura'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info del medicamento
              _MedicamentoHeader(medicamento: widget.medicamento),

              const SizedBox(height: 24),

              // Estado del seguro
              if (!tieneSeguro) ...[
                _NoInsurancePrompt(
                  onConfigurar: () => _mostrarConfiguracionSeguro(context),
                ),
                const SizedBox(height: 16),
              ],

              // Card de cobertura
              if (coberturaState.isLoading)
                const CoverageCardSkeleton()
              else if (coberturaState.hasResult)
                CoverageCard(
                  resultado: coberturaState.resultado!,
                  onContinuar: () =>
                      _irABuscarFarmacias(context, coberturaState.resultado!),
                  onSelectAlternativa: (alt) {
                    ref
                        .read(coberturaProvider.notifier)
                        .seleccionarAlternativa(alt);
                  },
                )
              else if (coberturaState.hasError)
                _ErrorCard(
                  mensaje: coberturaState.errorMessage ?? 'Error desconocido',
                  onReintentar: () {
                    ref
                        .read(coberturaProvider.notifier)
                        .verificarCobertura(widget.medicamento);
                  },
                ),

              const SizedBox(height: 24),

              // Nota informativa
              _InfoNote(),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarConfiguracionSeguro(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _InsuranceConfigSheet(
        onSeguroSeleccionado: (seguro) {
          ref.read(configurarSeguroProvider)(seguro);
          Navigator.pop(context);
          // Re-verificar con el nuevo seguro
          ref
              .read(coberturaProvider.notifier)
              .verificarCobertura(widget.medicamento);
        },
      ),
    );
  }

  void _irABuscarFarmacias(BuildContext context, CoberturaResult resultado) {
    context.push('/pharmacies', extra: resultado);
  }
}

/// Header con info del medicamento
class _MedicamentoHeader extends StatelessWidget {
  final Medicamento medicamento;

  const _MedicamentoHeader({required this.medicamento});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Semáforo pequeño
          SizedBox(
            width: 48,
            height: 48,
            child: BioequivalenciaSemaforo(
              status: medicamento.bioequivalencia,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicamento.dci.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${medicamento.concentracion} - ${medicamento.formaFarmaceutica}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (medicamento.enListado434)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Listado 434 MINSA',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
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

/// Prompt para configurar seguro
class _NoInsurancePrompt extends StatelessWidget {
  final VoidCallback onConfigurar;

  const _NoInsurancePrompt({required this.onConfigurar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sin seguro configurado',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Text(
                  'Configura tu EPS/SIS para ver copago',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onConfigurar,
            child: const Text('Configurar'),
          ),
        ],
      ),
    );
  }
}

/// Card de error
class _ErrorCard extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;

  const _ErrorCard({
    required this.mensaje,
    required this.onReintentar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onReintentar,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

/// Nota informativa
class _InfoNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: 20,
            color: AppColors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'La cobertura depende del petitorio de tu seguro. Los 434 medicamentos esenciales del MINSA tienen mayor probabilidad de estar cubiertos.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet para configurar seguro
class _InsuranceConfigSheet extends StatefulWidget {
  final Function(Seguro) onSeguroSeleccionado;

  const _InsuranceConfigSheet({required this.onSeguroSeleccionado});

  @override
  State<_InsuranceConfigSheet> createState() => _InsuranceConfigSheetState();
}

class _InsuranceConfigSheetState extends State<_InsuranceConfigSheet> {
  TipoSeguro? _tipoSeleccionado;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.8,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Selecciona tu seguro',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Esto nos permite calcular tu copago y verificar cobertura.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              // Opciones de seguro
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: TipoSeguro.values.map((tipo) {
                    final isSelected = tipo == _tipoSeleccionado;
                    return _SeguroOption(
                      tipo: tipo,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() => _tipoSeleccionado = tipo);
                      },
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),

              // Botón confirmar
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _tipoSeleccionado != null
                      ? () {
                          final seguro = Seguro(
                            id: 'user-insurance',
                            nombre: _tipoSeleccionado!.descripcion,
                            tipo: _tipoSeleccionado!,
                            porcentajeCobertura:
                                _tipoSeleccionado == TipoSeguro.ninguno
                                    ? 0.0
                                    : 0.80,
                          );
                          widget.onSeguroSeleccionado(seguro);
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Confirmar'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Opción de tipo de seguro
class _SeguroOption extends StatelessWidget {
  final TipoSeguro tipo;
  final bool isSelected;
  final VoidCallback onTap;

  const _SeguroOption({
    required this.tipo,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: tipo.descripcion,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(
                tipo.icono,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tipo.nombre,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      tipo.descripcion,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
