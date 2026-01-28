/// Resultado del escaneo OCR de una receta
class ScanResult {
  final String? dci;
  final String? concentracion;
  final String? formaFarmaceutica;
  final String? nombreComercial;
  final String textoCompleto;
  final double confianza;
  final ScanStatus status;
  final String? errorMessage;

  const ScanResult({
    this.dci,
    this.concentracion,
    this.formaFarmaceutica,
    this.nombreComercial,
    required this.textoCompleto,
    required this.confianza,
    required this.status,
    this.errorMessage,
  });

  /// Resultado exitoso
  factory ScanResult.success({
    required String dci,
    String? concentracion,
    String? formaFarmaceutica,
    String? nombreComercial,
    required String textoCompleto,
    required double confianza,
  }) {
    return ScanResult(
      dci: dci,
      concentracion: concentracion,
      formaFarmaceutica: formaFarmaceutica,
      nombreComercial: nombreComercial,
      textoCompleto: textoCompleto,
      confianza: confianza,
      status: ScanStatus.success,
    );
  }

  /// Resultado con error
  factory ScanResult.error(String message) {
    return ScanResult(
      textoCompleto: '',
      confianza: 0,
      status: ScanStatus.error,
      errorMessage: message,
    );
  }

  /// Resultado sin DCI encontrado
  factory ScanResult.noDciFound(String textoCompleto) {
    return ScanResult(
      textoCompleto: textoCompleto,
      confianza: 0,
      status: ScanStatus.noDciFound,
      errorMessage: 'No se identificó el principio activo (DCI)',
    );
  }

  bool get isSuccess => status == ScanStatus.success && dci != null;
}

/// Estado del escaneo
enum ScanStatus {
  success,
  error,
  noDciFound,
  processing,
}
