import 'seguro.dart';
import '../../../scan/domain/entities/medicamento.dart';

/// Resultado de verificación de cobertura de seguro
class CoberturaResult {
  final Medicamento medicamento;
  final Seguro? seguro;
  final bool estaCubierto;
  final double precioOriginal;
  final double copago;
  final double montoSeguro;
  final double ahorroVsMarca;
  final List<MedicamentoAlternativo>? alternativasCubiertas;
  final String? mensajeError;

  const CoberturaResult({
    required this.medicamento,
    this.seguro,
    required this.estaCubierto,
    required this.precioOriginal,
    required this.copago,
    required this.montoSeguro,
    required this.ahorroVsMarca,
    this.alternativasCubiertas,
    this.mensajeError,
  });

  /// Crea resultado para usuario sin seguro
  factory CoberturaResult.sinSeguro(Medicamento medicamento) {
    return CoberturaResult(
      medicamento: medicamento,
      seguro: null,
      estaCubierto: false,
      precioOriginal: medicamento.precioGenerico,
      copago: medicamento.precioGenerico, // Paga 100%
      montoSeguro: 0,
      ahorroVsMarca: medicamento.ahorro,
    );
  }

  /// Crea resultado cuando el medicamento está cubierto
  factory CoberturaResult.cubierto({
    required Medicamento medicamento,
    required Seguro seguro,
  }) {
    final copago = seguro.calcularCopago(medicamento.precioGenerico);
    final montoSeguro = seguro.calcularCobertura(medicamento.precioGenerico);

    return CoberturaResult(
      medicamento: medicamento,
      seguro: seguro,
      estaCubierto: true,
      precioOriginal: medicamento.precioGenerico,
      copago: copago,
      montoSeguro: montoSeguro,
      ahorroVsMarca: medicamento.precioMarca - copago,
    );
  }

  /// Crea resultado cuando el medicamento NO está cubierto
  factory CoberturaResult.noCubierto({
    required Medicamento medicamento,
    required Seguro seguro,
    List<MedicamentoAlternativo>? alternativas,
  }) {
    return CoberturaResult(
      medicamento: medicamento,
      seguro: seguro,
      estaCubierto: false,
      precioOriginal: medicamento.precioGenerico,
      copago: medicamento.precioGenerico, // Paga 100%
      montoSeguro: 0,
      ahorroVsMarca: medicamento.ahorro,
      alternativasCubiertas: alternativas,
    );
  }

  /// Tiene alternativas cubiertas disponibles
  bool get tieneAlternativas =>
      alternativasCubiertas != null && alternativasCubiertas!.isNotEmpty;

  /// Porcentaje de ahorro vs marca
  double get porcentajeAhorroVsMarca {
    if (medicamento.precioMarca <= 0) return 0;
    return (ahorroVsMarca / medicamento.precioMarca) * 100;
  }
}

/// Medicamento alternativo cubierto por seguro
class MedicamentoAlternativo {
  final Medicamento medicamento;
  final double copago;
  final bool esMismoComponente; // true si es mismo DCI

  const MedicamentoAlternativo({
    required this.medicamento,
    required this.copago,
    this.esMismoComponente = true,
  });
}

/// Estado de la verificación de cobertura
enum CoberturaStatus {
  inicial,
  verificando,
  verificado,
  error,
}

/// Estado del widget/provider de cobertura
class CoberturaState {
  final CoberturaStatus status;
  final CoberturaResult? resultado;
  final String? errorMessage;

  const CoberturaState({
    this.status = CoberturaStatus.inicial,
    this.resultado,
    this.errorMessage,
  });

  CoberturaState copyWith({
    CoberturaStatus? status,
    CoberturaResult? resultado,
    String? errorMessage,
  }) {
    return CoberturaState(
      status: status ?? this.status,
      resultado: resultado ?? this.resultado,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Estados de conveniencia
  bool get isLoading => status == CoberturaStatus.verificando;
  bool get hasError => status == CoberturaStatus.error;
  bool get hasResult =>
      status == CoberturaStatus.verificado && resultado != null;
}
