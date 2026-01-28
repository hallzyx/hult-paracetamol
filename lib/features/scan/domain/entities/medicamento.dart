/// Entidad de Medicamento
/// Representa un medicamento con su información de bioequivalencia
class Medicamento {
  final String id;
  final String dci; // Denominación Común Internacional
  final String nombreComercial;
  final String concentracion;
  final String formaFarmaceutica;
  final double precioMarca;
  final double precioGenerico;
  final BioequivalenciaStatus bioequivalencia;
  final String? certificacionDigemid;
  final String? laboratorio;
  final bool enListado434; // RM 220-2024-MINSA

  const Medicamento({
    required this.id,
    required this.dci,
    required this.nombreComercial,
    required this.concentracion,
    required this.formaFarmaceutica,
    required this.precioMarca,
    required this.precioGenerico,
    required this.bioequivalencia,
    this.certificacionDigemid,
    this.laboratorio,
    this.enListado434 = false,
  });

  /// Calcula el ahorro potencial
  double get ahorro => precioMarca - precioGenerico;

  /// Calcula el porcentaje de ahorro
  double get porcentajeAhorro {
    if (precioMarca <= 0) return 0;
    return (ahorro / precioMarca) * 100;
  }

  /// Copia con modificaciones
  Medicamento copyWith({
    String? id,
    String? dci,
    String? nombreComercial,
    String? concentracion,
    String? formaFarmaceutica,
    double? precioMarca,
    double? precioGenerico,
    BioequivalenciaStatus? bioequivalencia,
    String? certificacionDigemid,
    String? laboratorio,
    bool? enListado434,
  }) {
    return Medicamento(
      id: id ?? this.id,
      dci: dci ?? this.dci,
      nombreComercial: nombreComercial ?? this.nombreComercial,
      concentracion: concentracion ?? this.concentracion,
      formaFarmaceutica: formaFarmaceutica ?? this.formaFarmaceutica,
      precioMarca: precioMarca ?? this.precioMarca,
      precioGenerico: precioGenerico ?? this.precioGenerico,
      bioequivalencia: bioequivalencia ?? this.bioequivalencia,
      certificacionDigemid: certificacionDigemid ?? this.certificacionDigemid,
      laboratorio: laboratorio ?? this.laboratorio,
      enListado434: enListado434 ?? this.enListado434,
    );
  }
}

/// Estado de bioequivalencia del medicamento
enum BioequivalenciaStatus {
  /// Verde: Bioequivalente certificado por DIGEMID
  certificado,

  /// Amarillo: Genérico legal pero sin estudios de bioequivalencia
  sinCertificacion,

  /// Rojo: No es genérico / No intercambiable
  noGenerico,
}

/// Extensión para BioequivalenciaStatus
extension BioequivalenciaStatusX on BioequivalenciaStatus {
  String get titulo {
    switch (this) {
      case BioequivalenciaStatus.certificado:
        return 'Bioequivalente certificado';
      case BioequivalenciaStatus.sinCertificacion:
        return 'Genérico legal';
      case BioequivalenciaStatus.noGenerico:
        return 'No es genérico';
    }
  }

  String get descripcion {
    switch (this) {
      case BioequivalenciaStatus.certificado:
        return 'Estudios DIGEMID demuestran misma eficacia';
      case BioequivalenciaStatus.sinCertificacion:
        return 'Sin estudios de bioequivalencia aún';
      case BioequivalenciaStatus.noGenerico:
        return 'No se recomienda como alternativa';
    }
  }

  bool get esConfiable => this == BioequivalenciaStatus.certificado;
}
