/// Entidad de Farmacia
/// Representa una farmacia con información de ubicación y servicios
class Farmacia {
  final String id;
  final String nombre;
  final String direccion;
  final String? distrito;
  final double latitud;
  final double longitud;
  final String? telefono;
  final double rating;
  final int totalReviews;
  final bool tieneDelivery;
  final bool aceptaReservas;
  final String? horarioApertura;
  final String? horarioCierre;
  final CadenaFarmacia? cadena;
  final double confiabilidadStock; // 0.0 a 1.0 (95% = 0.95)

  const Farmacia({
    required this.id,
    required this.nombre,
    required this.direccion,
    this.distrito,
    required this.latitud,
    required this.longitud,
    this.telefono,
    this.rating = 0,
    this.totalReviews = 0,
    this.tieneDelivery = false,
    this.aceptaReservas = false,
    this.horarioApertura,
    this.horarioCierre,
    this.cadena,
    this.confiabilidadStock = 0.90,
  });

  /// Rating formateado (ej: "4.8")
  String get ratingFormateado => rating.toStringAsFixed(1);

  /// Confiabilidad en porcentaje (ej: "95%")
  String get confiabilidadPorcentaje =>
      '${(confiabilidadStock * 100).toInt()}%';

  /// Verifica si está abierta ahora (simplificado)
  bool get estaAbierta {
    // TODO: Implementar lógica real con horarios
    final hora = DateTime.now().hour;
    return hora >= 7 && hora < 22;
  }

  Farmacia copyWith({
    String? id,
    String? nombre,
    String? direccion,
    String? distrito,
    double? latitud,
    double? longitud,
    String? telefono,
    double? rating,
    int? totalReviews,
    bool? tieneDelivery,
    bool? aceptaReservas,
    String? horarioApertura,
    String? horarioCierre,
    CadenaFarmacia? cadena,
    double? confiabilidadStock,
  }) {
    return Farmacia(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      direccion: direccion ?? this.direccion,
      distrito: distrito ?? this.distrito,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      telefono: telefono ?? this.telefono,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      tieneDelivery: tieneDelivery ?? this.tieneDelivery,
      aceptaReservas: aceptaReservas ?? this.aceptaReservas,
      horarioApertura: horarioApertura ?? this.horarioApertura,
      horarioCierre: horarioCierre ?? this.horarioCierre,
      cadena: cadena ?? this.cadena,
      confiabilidadStock: confiabilidadStock ?? this.confiabilidadStock,
    );
  }
}

/// Cadenas de farmacias conocidas en Perú
enum CadenaFarmacia {
  inkafarma,
  mifarma,
  boticasSalud,
  arcangel,
  universalFarma,
  hogarYSalud,
  independiente,
}

extension CadenaFarmaciaX on CadenaFarmacia {
  String get nombre {
    switch (this) {
      case CadenaFarmacia.inkafarma:
        return 'InkaFarma';
      case CadenaFarmacia.mifarma:
        return 'MiFarma';
      case CadenaFarmacia.boticasSalud:
        return 'Boticas & Salud';
      case CadenaFarmacia.arcangel:
        return 'Boticas Arcángel';
      case CadenaFarmacia.universalFarma:
        return 'Universal Farma';
      case CadenaFarmacia.hogarYSalud:
        return 'Hogar y Salud';
      case CadenaFarmacia.independiente:
        return 'Farmacia Independiente';
    }
  }

  String? get logoAsset {
    switch (this) {
      case CadenaFarmacia.inkafarma:
        return 'assets/logos/inkafarma.png';
      case CadenaFarmacia.mifarma:
        return 'assets/logos/mifarma.png';
      default:
        return null;
    }
  }
}
