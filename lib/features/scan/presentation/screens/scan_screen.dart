import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/strings.dart';
import '../../providers/scan_provider.dart';
import '../widgets/scan_overlay.dart';
import 'scan_result_screen.dart';

/// Pantalla de escaneo de receta
/// User Flow 1: Paso inicial - captura de imagen
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);

    // Navegar a resultados cuando se complete
    ref.listen<ScanState>(scanProvider, (previous, next) {
      if (next.phase == ScanPhase.completed && next.medicamento != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ScanResultScreen(medicamento: next.medicamento!),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          AppStrings.scanTitle,
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: scanState.isLoading
          ? _buildProcessingView(scanState)
          : _buildCameraView(),
    );
  }

  Widget _buildCameraView() {
    return Stack(
      children: [
        // Placeholder de cámara (en producción: CameraPreview)
        Container(
          color: AppColors.textPrimary.withValues(alpha: 0.9),
        ),
        // Overlay con guía de escaneo
        const ScanOverlay(),
        // Instrucciones
        Positioned(
          top: 40,
          left: 24,
          right: 24,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.white70, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.scanInstruction,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Botones inferiores
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.8),
                  Colors.transparent,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Botón de captura
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: GestureDetector(
                      onTap: _handleCapture,
                      child: Semantics(
                        label: AppStrings.a11yScanButton,
                        button: true,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: AppColors.primary,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Texto del botón
                  const Text(
                    AppStrings.scanTakePhoto,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Opción manual
                  TextButton.icon(
                    onPressed: _handleManualEntry,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text(AppStrings.homeManualButton),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingView(ScanState state) {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animación de procesamiento
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: state.progress),
                duration: const Duration(milliseconds: 300),
                builder: (context, value, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 6,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                      Text(
                        '${(value * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Mensaje de estado
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  state.message,
                  key: ValueKey(state.message),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              // Submensaje
              Text(
                _getSubMessage(state.phase),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getSubMessage(ScanPhase phase) {
    switch (phase) {
      case ScanPhase.capturing:
        return 'Preparando imagen para análisis';
      case ScanPhase.processing:
        return 'Extrayendo texto de la receta';
      case ScanPhase.identifying:
        return 'Buscando principio activo (DCI)';
      case ScanPhase.searching:
        return 'Consultando base de datos DIGEMID';
      default:
        return '';
    }
  }

  void _handleCapture() {
    // En producción: capturar imagen con camera package
    // Simular escaneo
    ref.read(scanProvider.notifier).startScan('/path/to/image.jpg');
  }

  void _handleManualEntry() {
    // TODO: Navegar a pantalla de entrada manual
  }
}
