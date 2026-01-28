import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/scan_result.dart';
import '../domain/entities/medicamento.dart';

/// Estado del proceso de escaneo
class ScanState {
  final ScanPhase phase;
  final double progress;
  final String message;
  final ScanResult? scanResult;
  final Medicamento? medicamento;
  final String? errorMessage;

  const ScanState({
    required this.phase,
    this.progress = 0,
    this.message = '',
    this.scanResult,
    this.medicamento,
    this.errorMessage,
  });

  factory ScanState.initial() {
    return const ScanState(phase: ScanPhase.idle);
  }

  ScanState copyWith({
    ScanPhase? phase,
    double? progress,
    String? message,
    ScanResult? scanResult,
    Medicamento? medicamento,
    String? errorMessage,
  }) {
    return ScanState(
      phase: phase ?? this.phase,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      scanResult: scanResult ?? this.scanResult,
      medicamento: medicamento ?? this.medicamento,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isLoading =>
      phase == ScanPhase.capturing ||
      phase == ScanPhase.processing ||
      phase == ScanPhase.identifying ||
      phase == ScanPhase.searching;

  bool get hasError => phase == ScanPhase.error;

  bool get hasResult => phase == ScanPhase.completed && medicamento != null;
}

/// Fases del proceso de escaneo
enum ScanPhase {
  idle,
  capturing,
  processing,
  identifying,
  searching,
  completed,
  error,
}

/// Notifier para el proceso de escaneo
class ScanNotifier extends StateNotifier<ScanState> {
  ScanNotifier() : super(ScanState.initial());

  /// Inicia el proceso de escaneo
  Future<void> startScan(String imagePath) async {
    // Fase 1: Capturando
    state = state.copyWith(
      phase: ScanPhase.capturing,
      progress: 0.1,
      message: 'Capturando imagen...',
    );
    await Future.delayed(const Duration(milliseconds: 500));

    // Fase 2: Procesando OCR
    state = state.copyWith(
      phase: ScanPhase.processing,
      progress: 0.3,
      message: 'Analizando receta...',
    );
    await Future.delayed(const Duration(milliseconds: 800));

    // Fase 3: Identificando DCI
    state = state.copyWith(
      phase: ScanPhase.identifying,
      progress: 0.6,
      message: 'Identificando medicamento...',
    );
    await Future.delayed(const Duration(milliseconds: 600));

    // Fase 4: Buscando genéricos
    state = state.copyWith(
      phase: ScanPhase.searching,
      progress: 0.9,
      message: 'Buscando genéricos bioequivalentes...',
    );
    await Future.delayed(const Duration(milliseconds: 500));

    // Simular resultado exitoso (en producción: usar ML Kit OCR)
    final scanResult = ScanResult.success(
      dci: 'Losartán',
      concentracion: '50 mg',
      formaFarmaceutica: 'Tableta',
      nombreComercial: 'Cozaar',
      textoCompleto: 'Losartán 50mg tabletas - 1 caja x 30 tabletas',
      confianza: 0.95,
    );

    // Simular medicamento encontrado
    final medicamento = Medicamento(
      id: '1',
      dci: 'Losartán',
      nombreComercial: 'Cozaar',
      concentracion: '50 mg',
      formaFarmaceutica: 'Tableta',
      precioMarca: 85.00,
      precioGenerico: 12.50,
      bioequivalencia: BioequivalenciaStatus.certificado,
      certificacionDigemid: 'CERT-2024-001234',
      laboratorio: 'Medifarma',
      enListado434: true,
    );

    state = state.copyWith(
      phase: ScanPhase.completed,
      progress: 1.0,
      message: 'Completado',
      scanResult: scanResult,
      medicamento: medicamento,
    );
  }

  /// Simula un error de escaneo
  void setError(String message) {
    state = state.copyWith(
      phase: ScanPhase.error,
      errorMessage: message,
    );
  }

  /// Reinicia el estado
  void reset() {
    state = ScanState.initial();
  }

  /// Simula escaneo con medicamento sin bioequivalencia
  Future<void> startScanYellow(String imagePath) async {
    state = state.copyWith(
      phase: ScanPhase.processing,
      progress: 0.5,
      message: 'Analizando receta...',
    );
    await Future.delayed(const Duration(seconds: 2));

    final medicamento = Medicamento(
      id: '2',
      dci: 'Metformina',
      nombreComercial: 'Glucophage',
      concentracion: '850 mg',
      formaFarmaceutica: 'Tableta',
      precioMarca: 65.00,
      precioGenerico: 18.50,
      bioequivalencia: BioequivalenciaStatus.sinCertificacion,
      enListado434: true,
    );

    state = state.copyWith(
      phase: ScanPhase.completed,
      progress: 1.0,
      medicamento: medicamento,
    );
  }
}

/// Provider del estado de escaneo
final scanProvider = StateNotifierProvider<ScanNotifier, ScanState>((ref) {
  return ScanNotifier();
});
