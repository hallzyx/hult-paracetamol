/// Entidad de Seguro (EPS/SIS)
/// Representa el seguro médico del usuario
class Seguro {
  final String id;
  final String nombre;
  final TipoSeguro tipo;
  final String? numeroAfiliacion;
  final String? titular;
  final DateTime? vigenciaHasta;
  final double porcentajeCobertura; // ej: 80% = 0.80

  const Seguro({
    required this.id,
    required this.nombre,
    required this.tipo,
    this.numeroAfiliacion,
    this.titular,
    this.vigenciaHasta,
    this.porcentajeCobertura = 0.80,
  });

  /// Verifica si el seguro está vigente
  bool get estaVigente {
    if (vigenciaHasta == null) return true;
    return DateTime.now().isBefore(vigenciaHasta!);
  }

  /// Calcula el copago dado un precio
  double calcularCopago(double precioMedicamento) {
    return precioMedicamento * (1 - porcentajeCobertura);
  }

  /// Monto que cubre el seguro
  double calcularCobertura(double precioMedicamento) {
    return precioMedicamento * porcentajeCobertura;
  }

  Seguro copyWith({
    String? id,
    String? nombre,
    TipoSeguro? tipo,
    String? numeroAfiliacion,
    String? titular,
    DateTime? vigenciaHasta,
    double? porcentajeCobertura,
  }) {
    return Seguro(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      numeroAfiliacion: numeroAfiliacion ?? this.numeroAfiliacion,
      titular: titular ?? this.titular,
      vigenciaHasta: vigenciaHasta ?? this.vigenciaHasta,
      porcentajeCobertura: porcentajeCobertura ?? this.porcentajeCobertura,
    );
  }
}

/// Tipos de seguro disponibles en Perú
enum TipoSeguro {
  /// Seguro Integral de Salud (público)
  sis,

  /// Entidad Prestadora de Salud (privado)
  eps,

  /// EsSalud (seguro social)
  essalud,

  /// Sin seguro
  ninguno,
}

/// Extensión para TipoSeguro
extension TipoSeguroX on TipoSeguro {
  String get nombre {
    switch (this) {
      case TipoSeguro.sis:
        return 'SIS';
      case TipoSeguro.eps:
        return 'EPS';
      case TipoSeguro.essalud:
        return 'EsSalud';
      case TipoSeguro.ninguno:
        return 'Sin seguro';
    }
  }

  String get descripcion {
    switch (this) {
      case TipoSeguro.sis:
        return 'Seguro Integral de Salud';
      case TipoSeguro.eps:
        return 'Entidad Prestadora de Salud';
      case TipoSeguro.essalud:
        return 'Seguro Social de Salud';
      case TipoSeguro.ninguno:
        return 'Pago 100% de bolsillo';
    }
  }

  String get icono {
    switch (this) {
      case TipoSeguro.sis:
        return '🏥';
      case TipoSeguro.eps:
        return '🏢';
      case TipoSeguro.essalud:
        return '⚕️';
      case TipoSeguro.ninguno:
        return '💰';
    }
  }
}
