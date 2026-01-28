import 'farmacia.dart';
import '../../../scan/domain/entities/medicamento.dart';

/// Información de stock de un medicamento en una farmacia
class StockInfo {
  final Farmacia farmacia;
  final Medicamento medicamento;
  final bool tieneStock;
  final int? cantidadDisponible;
  final double precio;
  final DateTime ultimaVerificacion;
  final double distanciaKm;
  final StockConfiabilidad confiabilidad;

  const StockInfo({
    required this.farmacia,
    required this.medicamento,
    required this.tieneStock,
    this.cantidadDisponible,
    required this.precio,
    required this.ultimaVerificacion,
    required this.distanciaKm,
    this.confiabilidad = StockConfiabilidad.alta,
  });

  /// Tiempo desde última verificación en texto legible
  String get tiempoDesdeVerificacion {
    final diferencia = DateTime.now().difference(ultimaVerificacion);

    if (diferencia.inMinutes < 60) {
      return 'hace ${diferencia.inMinutes} min';
    } else if (diferencia.inHours < 24) {
      return 'hace ${diferencia.inHours}h';
    } else {
      return 'hace ${diferencia.inDays}d';
    }
  }

  /// Distancia formateada
  String get distanciaFormateada {
    if (distanciaKm < 1) {
      return '${(distanciaKm * 1000).toInt()}m';
    }
    return '${distanciaKm.toStringAsFixed(1)}km';
  }

  /// Precio formateado en soles
  String get precioFormateado => 'S/${precio.toStringAsFixed(2)}';

  StockInfo copyWith({
    Farmacia? farmacia,
    Medicamento? medicamento,
    bool? tieneStock,
    int? cantidadDisponible,
    double? precio,
    DateTime? ultimaVerificacion,
    double? distanciaKm,
    StockConfiabilidad? confiabilidad,
  }) {
    return StockInfo(
      farmacia: farmacia ?? this.farmacia,
      medicamento: medicamento ?? this.medicamento,
      tieneStock: tieneStock ?? this.tieneStock,
      cantidadDisponible: cantidadDisponible ?? this.cantidadDisponible,
      precio: precio ?? this.precio,
      ultimaVerificacion: ultimaVerificacion ?? this.ultimaVerificacion,
      distanciaKm: distanciaKm ?? this.distanciaKm,
      confiabilidad: confiabilidad ?? this.confiabilidad,
    );
  }
}

/// Nivel de confiabilidad del reporte de stock
enum StockConfiabilidad {
  alta, // >90% verificado recientemente
  media, // 70-90% o verificado hace tiempo
  baja, // <70% o reportado por usuarios
}

extension StockConfiabilidadX on StockConfiabilidad {
  String get etiqueta {
    switch (this) {
      case StockConfiabilidad.alta:
        return 'Stock verificado';
      case StockConfiabilidad.media:
        return 'Stock probable';
      case StockConfiabilidad.baja:
        return 'Confirmar stock';
    }
  }

  String get icono {
    switch (this) {
      case StockConfiabilidad.alta:
        return '✅';
      case StockConfiabilidad.media:
        return '🔄';
      case StockConfiabilidad.baja:
        return '❓';
    }
  }

  int get porcentaje {
    switch (this) {
      case StockConfiabilidad.alta:
        return 95;
      case StockConfiabilidad.media:
        return 80;
      case StockConfiabilidad.baja:
        return 60;
    }
  }
}

/// Filtros para búsqueda de farmacias
enum PharmacyFilter {
  precio,
  distancia,
  rating,
}

extension PharmacyFilterX on PharmacyFilter {
  String get label {
    switch (this) {
      case PharmacyFilter.precio:
        return 'Precio';
      case PharmacyFilter.distancia:
        return 'Distancia';
      case PharmacyFilter.rating:
        return 'Rating';
    }
  }

  String get icono {
    switch (this) {
      case PharmacyFilter.precio:
        return '💰';
      case PharmacyFilter.distancia:
        return '📍';
      case PharmacyFilter.rating:
        return '⭐';
    }
  }
}

/// Estado de la búsqueda de farmacias
enum PharmacySearchStatus {
  inicial,
  buscando,
  expandiendo, // Expandiendo radio de búsqueda
  encontrado,
  sinResultados,
  error,
}

/// Estado del provider de farmacias
class PharmacySearchState {
  final PharmacySearchStatus status;
  final List<StockInfo> farmacias;
  final PharmacyFilter filtroActivo;
  final double radioKm;
  final String? errorMessage;

  const PharmacySearchState({
    this.status = PharmacySearchStatus.inicial,
    this.farmacias = const [],
    this.filtroActivo = PharmacyFilter.distancia,
    this.radioKm = 5.0,
    this.errorMessage,
  });

  PharmacySearchState copyWith({
    PharmacySearchStatus? status,
    List<StockInfo>? farmacias,
    PharmacyFilter? filtroActivo,
    double? radioKm,
    String? errorMessage,
  }) {
    return PharmacySearchState(
      status: status ?? this.status,
      farmacias: farmacias ?? this.farmacias,
      filtroActivo: filtroActivo ?? this.filtroActivo,
      radioKm: radioKm ?? this.radioKm,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Estados de conveniencia
  bool get isLoading =>
      status == PharmacySearchStatus.buscando ||
      status == PharmacySearchStatus.expandiendo;
  bool get hasResults =>
      status == PharmacySearchStatus.encontrado && farmacias.isNotEmpty;
  bool get noResults => status == PharmacySearchStatus.sinResultados;
  bool get hasError => status == PharmacySearchStatus.error;

  /// Farmacias ordenadas según filtro activo
  List<StockInfo> get farmaciasFiltradas {
    final lista = List<StockInfo>.from(farmacias);
    switch (filtroActivo) {
      case PharmacyFilter.precio:
        lista.sort((a, b) => a.precio.compareTo(b.precio));
        break;
      case PharmacyFilter.distancia:
        lista.sort((a, b) => a.distanciaKm.compareTo(b.distanciaKm));
        break;
      case PharmacyFilter.rating:
        lista.sort((a, b) => b.farmacia.rating.compareTo(a.farmacia.rating));
        break;
    }
    return lista;
  }
}
