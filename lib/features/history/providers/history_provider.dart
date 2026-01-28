import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genericos_app/core/services/storage_service.dart';

/// Modelo de item de historial de búsqueda
class SearchHistoryItem {
  final String id;
  final String nombre;
  final String concentracion;
  final String formaFarmaceutica;
  final DateTime fecha;

  const SearchHistoryItem({
    required this.id,
    required this.nombre,
    required this.concentracion,
    required this.formaFarmaceutica,
    required this.fecha,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'concentracion': concentracion,
        'formaFarmaceutica': formaFarmaceutica,
        'fecha': fecha.toIso8601String(),
      };

  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) {
    return SearchHistoryItem(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      concentracion: json['concentracion'] as String,
      formaFarmaceutica: json['formaFarmaceutica'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
    );
  }
}

/// Modelo de item de historial de reserva
class ReserveHistoryItem {
  final String id;
  final String medicamentoNombre;
  final String farmaciaNombre;
  final String farmaciaDistrito;
  final double precio;
  final int cantidad;
  final DateTime fecha;
  final String estado; // pendiente, completada, cancelada

  const ReserveHistoryItem({
    required this.id,
    required this.medicamentoNombre,
    required this.farmaciaNombre,
    required this.farmaciaDistrito,
    required this.precio,
    required this.cantidad,
    required this.fecha,
    required this.estado,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicamentoNombre': medicamentoNombre,
        'farmaciaNombre': farmaciaNombre,
        'farmaciaDistrito': farmaciaDistrito,
        'precio': precio,
        'cantidad': cantidad,
        'fecha': fecha.toIso8601String(),
        'estado': estado,
      };

  factory ReserveHistoryItem.fromJson(Map<String, dynamic> json) {
    return ReserveHistoryItem(
      id: json['id'] as String,
      medicamentoNombre: json['medicamentoNombre'] as String,
      farmaciaNombre: json['farmaciaNombre'] as String,
      farmaciaDistrito: json['farmaciaDistrito'] as String,
      precio: (json['precio'] as num).toDouble(),
      cantidad: json['cantidad'] as int,
      fecha: DateTime.parse(json['fecha'] as String),
      estado: json['estado'] as String,
    );
  }
}

/// Modelo de item de historial de validación
class ValidationHistoryItem {
  final String id;
  final String medicamentoNombre;
  final String farmaciaNombre;
  final DateTime fecha;
  final bool exitosa;
  final int puntosGanados;
  final bool reportoProblema;

  const ValidationHistoryItem({
    required this.id,
    required this.medicamentoNombre,
    required this.farmaciaNombre,
    required this.fecha,
    required this.exitosa,
    required this.puntosGanados,
    required this.reportoProblema,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicamentoNombre': medicamentoNombre,
        'farmaciaNombre': farmaciaNombre,
        'fecha': fecha.toIso8601String(),
        'exitosa': exitosa,
        'puntosGanados': puntosGanados,
        'reportoProblema': reportoProblema,
      };

  factory ValidationHistoryItem.fromJson(Map<String, dynamic> json) {
    return ValidationHistoryItem(
      id: json['id'] as String,
      medicamentoNombre: json['medicamentoNombre'] as String,
      farmaciaNombre: json['farmaciaNombre'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      exitosa: json['exitosa'] as bool,
      puntosGanados: json['puntosGanados'] as int,
      reportoProblema: json['reportoProblema'] as bool,
    );
  }
}

/// State para el historial
class HistoryState {
  final List<SearchHistoryItem> busquedas;
  final List<ReserveHistoryItem> reservas;
  final List<ValidationHistoryItem> validaciones;

  const HistoryState({
    this.busquedas = const [],
    this.reservas = const [],
    this.validaciones = const [],
  });

  HistoryState copyWith({
    List<SearchHistoryItem>? busquedas,
    List<ReserveHistoryItem>? reservas,
    List<ValidationHistoryItem>? validaciones,
  }) {
    return HistoryState(
      busquedas: busquedas ?? this.busquedas,
      reservas: reservas ?? this.reservas,
      validaciones: validaciones ?? this.validaciones,
    );
  }
}

/// Provider principal de historial con persistencia
final historyProvider =
    StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return HistoryNotifier(storage);
});

/// Notifier que maneja el historial con persistencia
class HistoryNotifier extends StateNotifier<HistoryState> {
  final StorageService _storage;

  HistoryNotifier(this._storage) : super(const HistoryState()) {
    _loadFromStorage();
  }

  /// Carga el historial desde el almacenamiento local
  void _loadFromStorage() {
    // Cargar búsquedas
    final savedSearches = _storage.getSearchHistory();
    final busquedas =
        savedSearches.map((e) => SearchHistoryItem.fromJson(e)).toList();

    // Cargar reservas
    final savedReserves = _storage.getReserveHistory();
    final reservas =
        savedReserves.map((e) => ReserveHistoryItem.fromJson(e)).toList();

    // Cargar validaciones
    final savedValidations = _storage.getValidationHistory();
    final validaciones =
        savedValidations.map((e) => ValidationHistoryItem.fromJson(e)).toList();

    state = HistoryState(
      busquedas: busquedas,
      reservas: reservas,
      validaciones: validaciones,
    );
  }

  /// Agrega una búsqueda al historial
  Future<void> agregarBusqueda(SearchHistoryItem item) async {
    // Evitar duplicados recientes (mismo medicamento en últimos 5 min)
    final duplicado = state.busquedas.any((b) =>
        b.nombre == item.nombre &&
        DateTime.now().difference(b.fecha).inMinutes < 5);

    if (duplicado) return;

    final nuevaLista = [item, ...state.busquedas];
    state = state.copyWith(busquedas: nuevaLista);
    await _storage.addSearchToHistory(item.toJson());
  }

  /// Agrega una reserva al historial
  Future<void> agregarReserva(ReserveHistoryItem item) async {
    final nuevaLista = [item, ...state.reservas];
    state = state.copyWith(reservas: nuevaLista);
    await _storage.addReserveToHistory(item.toJson());
  }

  /// Agrega una validación al historial
  Future<void> agregarValidacion(ValidationHistoryItem item) async {
    final nuevaLista = [item, ...state.validaciones];
    state = state.copyWith(validaciones: nuevaLista);
    await _storage.addValidationToHistory(item.toJson());
  }

  /// Limpia el historial de búsquedas
  Future<void> limpiarBusquedas() async {
    state = state.copyWith(busquedas: []);
    await _storage.clearSearchHistory();
  }
}

/// Provider para obtener solo las búsquedas
final searchHistoryProvider = Provider<List<SearchHistoryItem>>((ref) {
  return ref.watch(historyProvider).busquedas;
});

/// Provider para obtener solo las reservas
final reserveHistoryProvider = Provider<List<ReserveHistoryItem>>((ref) {
  return ref.watch(historyProvider).reservas;
});

/// Provider para obtener solo las validaciones
final validationHistoryProvider = Provider<List<ValidationHistoryItem>>((ref) {
  return ref.watch(historyProvider).validaciones;
});
