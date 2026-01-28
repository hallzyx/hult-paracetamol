import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/bioequivalencia_semaforo.dart';
import '../../../../shared/widgets/price_comparison_card.dart';
import '../../domain/entities/medicamento.dart';
import '../../providers/scan_provider.dart';

/// Pantalla de resultados del escaneo
/// User Flow 1: Resultado con semáforo de bioequivalencia
class ScanResultScreen extends ConsumerStatefulWidget {
  final Medicamento medicamento;

  const ScanResultScreen({
    super.key,
    required this.medicamento,
  });

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _showCertification = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1, curve: Curves.easeOut),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.resultsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.read(scanProvider.notifier).reset();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: _handleShare,
            tooltip: 'Compartir resultado',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con DCI
                _buildDciHeader(),
                const SizedBox(height: 20),
                // Semáforo de bioequivalencia
                _buildBioequivalenciaSection(),
                const SizedBox(height: 24),
                // Comparación de precios
                PriceComparisonCard(
                  medicamento: widget.medicamento,
                  onSelectGeneric: _handleSelectGeneric,
                ),
                const SizedBox(height: 24),
                // Información adicional
                _buildInfoSection(),
                const SizedBox(height: 24),
                // Botones de acción
                _buildActionButtons(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDciHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  AppStrings.resultsDCI,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _showDciTooltip,
                child: const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.medicamento.dci.toUpperCase(),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.medicamento.concentracion} • ${widget.medicamento.formaFarmaceutica}',
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          if (widget.medicamento.enListado434) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified, size: 16, color: AppColors.success),
                  SizedBox(width: 6),
                  Text(
                    'En listado de 434 genéricos obligatorios',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBioequivalenciaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BioequivalenciaSemaforo(
          status: widget.medicamento.bioequivalencia,
          expanded: true,
          onTap: () {
            setState(() {
              _showCertification = !_showCertification;
            });
          },
        ),
        // Información expandible de certificación
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: _buildCertificationDetails(),
          crossFadeState: _showCertification
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
      ],
    );
  }

  Widget _buildCertificationDetails() {
    if (widget.medicamento.bioequivalencia !=
        BioequivalenciaStatus.certificado) {
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.warningLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline,
                    size: 18, color: AppColors.warningDark),
                SizedBox(width: 8),
                Text(
                  '¿Qué significa esto?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warningDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Este medicamento es genérico y legal, pero aún no cuenta con estudios que certifiquen su bioequivalencia con el medicamento de marca. Esto no significa que sea menos efectivo, solo que no hay estudios formales que lo demuestren.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _showBioequivalenciaInfo,
              icon: const Icon(Icons.school_outlined, size: 18),
              label: const Text('Aprender más sobre bioequivalencia'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: AppColors.warningDark,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified, size: 18, color: AppColors.success),
              const SizedBox(width: 8),
              const Text(
                'Certificación DIGEMID',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.successDark,
                ),
              ),
              const Spacer(),
              Text(
                widget.medicamento.certificacionDigemid ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Estudios científicos certificados por DIGEMID demuestran que este genérico tiene la misma eficacia y seguridad que el medicamento de marca.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _viewDiGemidCertification,
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text('Ver certificación completa'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.success,
              side: const BorderSide(color: AppColors.success),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Información del medicamento',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Marca comercial', widget.medicamento.nombreComercial),
          _buildInfoRow('Laboratorio',
              widget.medicamento.laboratorio ?? 'No especificado'),
          _buildInfoRow('Concentración', widget.medicamento.concentracion),
          _buildInfoRow(
              'Forma farmacéutica', widget.medicamento.formaFarmaceutica),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Botón primario - Continuar a Flow 2
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _handleContinueToStock,
            icon: const Icon(Icons.location_on_outlined),
            label: const Text('Buscar farmacias con stock'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Botón secundario - Ver más opciones
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _handleViewMoreOptions,
            icon: const Icon(Icons.list_alt),
            label: const Text('Ver más genéricos disponibles'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  void _showDciTooltip() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.medication_outlined, color: AppColors.primary),
            SizedBox(width: 12),
            Text('¿Qué es el DCI?'),
          ],
        ),
        content: const Text(
          AppStrings.tooltipDCI,
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showBioequivalenciaInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.science_outlined, color: AppColors.primary),
            SizedBox(width: 12),
            Text('Bioequivalencia'),
          ],
        ),
        content: const Text(
          AppStrings.tooltipBioequivalencia,
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _viewDiGemidCertification() {
    // TODO: Abrir enlace a DIGEMID
    HapticFeedback.lightImpact();
  }

  void _handleSelectGeneric() {
    HapticFeedback.mediumImpact();
    _handleContinueToStock();
  }

  void _handleContinueToStock() {
    // TODO: Navegar a Flow 2 - Verificar stock
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Próximamente: Buscar farmacias con stock'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleViewMoreOptions() {
    // TODO: Mostrar lista de genéricos alternativos
    HapticFeedback.lightImpact();
  }

  void _handleShare() {
    // TODO: Compartir resultado
    HapticFeedback.lightImpact();
  }
}
