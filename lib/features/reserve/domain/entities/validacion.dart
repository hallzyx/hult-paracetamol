import 'package:genericos_app/features/pharmacy/domain/entities/farmacia.dart';
import 'package:genericos_app/features/scan/domain/entities/medicamento.dart';

/// Entidad de Validación Post-Compra
/// Representa el feedback del usuario después de una compra
class Validacion {
  final String id;
  final String? reservaId;
  final Farmacia farmacia;
  final Medicamento medicamento;
  final DateTime fechaVisita;
  final DateTime creadaEn;
  final ValidacionResultado resultado;
  final int? rating; // 1-5 estrellas
  final String? comentario;
  final List<ProblemaReportado> problemas;
  final String? fotoEvidenciaUrl;
  final int puntosGanados;

  const Validacion({
    required this.id,
    this.reservaId,
    required this.farmacia,
    required this.medicamento,
    required this.fechaVisita,
    required this.creadaEn,
    required this.resultado,
    this.rating,
    this.comentario,
    this.problemas = const [],
    this.fotoEvidenciaUrl,
    this.puntosGanados = 0,
  });

  /// Calcula puntos según resultado y evidencia
  static int calcularPuntos({
    required ValidacionResultado resultado,
    bool tieneEvidencia = false,
    bool esViolacionLey = false,
  }) {
    int puntos = 10; // Base por validación

    if (tieneEvidencia) puntos += 15; // Bonus por foto
    if (esViolacionLey) puntos += 25; // Bonus por reportar violación

    return puntos;
  }

  Validacion copyWith({
    String? id,
    String? reservaId,
    Farmacia? farmacia,
    Medicamento? medicamento,
    DateTime? fechaVisita,
    DateTime? creadaEn,
    ValidacionResultado? resultado,
    int? rating,
    String? comentario,
    List<ProblemaReportado>? problemas,
    String? fotoEvidenciaUrl,
    int? puntosGanados,
  }) {
    return Validacion(
      id: id ?? this.id,
      reservaId: reservaId ?? this.reservaId,
      farmacia: farmacia ?? this.farmacia,
      medicamento: medicamento ?? this.medicamento,
      fechaVisita: fechaVisita ?? this.fechaVisita,
      creadaEn: creadaEn ?? this.creadaEn,
      resultado: resultado ?? this.resultado,
      rating: rating ?? this.rating,
      comentario: comentario ?? this.comentario,
      problemas: problemas ?? this.problemas,
      fotoEvidenciaUrl: fotoEvidenciaUrl ?? this.fotoEvidenciaUrl,
      puntosGanados: puntosGanados ?? this.puntosGanados,
    );
  }
}

/// Resultado de la validación
enum ValidacionResultado {
  exito, // Todo bien
  problemaReportado, // Hubo problemas
}

/// Tipos de problemas que se pueden reportar
enum ProblemaReportado {
  noTenianMedicamento,
  precioDiferente,
  medicamentoIncorrecto,
  malServicio,
  otro,
}

extension ProblemaReportadoX on ProblemaReportado {
  String get label {
    switch (this) {
      case ProblemaReportado.noTenianMedicamento:
        return 'No tenían el medicamento';
      case ProblemaReportado.precioDiferente:
        return 'Precio diferente al mostrado';
      case ProblemaReportado.medicamentoIncorrecto:
        return 'Medicamento incorrecto';
      case ProblemaReportado.malServicio:
        return 'Mal servicio';
      case ProblemaReportado.otro:
        return 'Otro problema';
    }
  }

  String get icono {
    switch (this) {
      case ProblemaReportado.noTenianMedicamento:
        return '📦';
      case ProblemaReportado.precioDiferente:
        return '💰';
      case ProblemaReportado.medicamentoIncorrecto:
        return '💊';
      case ProblemaReportado.malServicio:
        return '👎';
      case ProblemaReportado.otro:
        return '❓';
    }
  }

  /// Si el problema es una violación de RM 220-2024-MINSA
  bool get esViolacionLey {
    return this == ProblemaReportado.noTenianMedicamento;
  }

  /// Gravedad del problema (para priorizar reportes)
  ProblemaSeveridad get severidad {
    switch (this) {
      case ProblemaReportado.medicamentoIncorrecto:
        return ProblemaSeveridad.critico;
      case ProblemaReportado.noTenianMedicamento:
        return ProblemaSeveridad.alto;
      case ProblemaReportado.precioDiferente:
        return ProblemaSeveridad.medio;
      case ProblemaReportado.malServicio:
      case ProblemaReportado.otro:
        return ProblemaSeveridad.bajo;
    }
  }
}

enum ProblemaSeveridad {
  critico, // Reportar a DIGEMID
  alto, // Violación de ley
  medio, // Actualizar datos
  bajo, // Solo feedback
}

/// Estado del flujo de validación
enum ValidationFlowStatus {
  inicial,
  seleccionandoResultado,
  reportandoProblema,
  calificando,
  enviando,
  completado,
  error,
}

/// Estado del provider de validación
class ValidationState {
  final ValidationFlowStatus status;
  final Validacion? validacion;
  final String? errorMessage;

  const ValidationState({
    this.status = ValidationFlowStatus.inicial,
    this.validacion,
    this.errorMessage,
  });

  ValidationState copyWith({
    ValidationFlowStatus? status,
    Validacion? validacion,
    String? errorMessage,
  }) {
    return ValidationState(
      status: status ?? this.status,
      validacion: validacion ?? this.validacion,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isLoading => status == ValidationFlowStatus.enviando;
  bool get isCompleted => status == ValidationFlowStatus.completado;
  bool get hasError => status == ValidationFlowStatus.error;
}
