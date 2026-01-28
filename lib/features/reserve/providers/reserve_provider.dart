import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genericos_app/features/reserve/domain/entities/reserva.dart';
import 'package:genericos_app/features/pharmacy/domain/entities/stock_info.dart';

/// Provider para el StockInfo seleccionado para reservar
final stockInfoSeleccionadoProvider = StateProvider<StockInfo?>((ref) => null);

/// Provider para los horarios disponibles de retiro
final horariosDisponiblesProvider = Provider<List<DateTime>>((ref) {
  return _generarHorariosDisponibles();
});

/// Genera horarios disponibles para hoy (cada 30 min desde ahora hasta cierre)
List<DateTime> _generarHorariosDisponibles() {
  final ahora = DateTime.now();
  final horarios = <DateTime>[];

  // Redondear al siguiente intervalo de 30 minutos
  var siguiente = DateTime(
    ahora.year,
    ahora.month,
    ahora.day,
    ahora.hour,
    ahora.minute >= 30 ? 30 : 0,
  );

  // Si ya pasó, ir al siguiente slot
  if (siguiente.isBefore(ahora)) {
    siguiente = siguiente.add(const Duration(minutes: 30));
  }

  // Agregar 1 hora de preparación mínima
  siguiente = siguiente.add(const Duration(hours: 1));

  // Generar slots hasta las 21:00
  final cierre = DateTime(ahora.year, ahora.month, ahora.day, 21, 0);

  while (siguiente.isBefore(cierre)) {
    horarios.add(siguiente);
    siguiente = siguiente.add(const Duration(minutes: 30));
  }

  return horarios;
}

/// Provider principal para el flujo de reserva
final reserveProvider =
    StateNotifierProvider<ReserveNotifier, ReserveState>((ref) {
  return ReserveNotifier(ref);
});

/// Notifier que maneja el estado del flujo de reserva
class ReserveNotifier extends StateNotifier<ReserveState> {
  final Ref _ref;

  ReserveNotifier(this._ref) : super(const ReserveState());

  /// Inicia el flujo de reserva con el stock seleccionado
  void iniciarReserva(StockInfo stockInfo) {
    _ref.read(stockInfoSeleccionadoProvider.notifier).state = stockInfo;
    state = state.copyWith(
      status: ReserveFlowStatus.ingresandoDatos,
      horariosDisponibles: _generarHorariosDisponibles(),
    );
  }

  /// Avanza al paso de selección de hora
  void avanzarASeleccionHora() {
    state = state.copyWith(status: ReserveFlowStatus.seleccionandoHora);
  }

  /// Procesa la reserva
  Future<void> crearReserva({
    required String nombreContacto,
    required String telefonoContacto,
    required DateTime horaRetiro,
    required int cantidad,
  }) async {
    final stockInfo = _ref.read(stockInfoSeleccionadoProvider);
    if (stockInfo == null) {
      state = state.copyWith(
        status: ReserveFlowStatus.error,
        errorMessage: 'No se ha seleccionado un medicamento',
      );
      return;
    }

    state = state.copyWith(status: ReserveFlowStatus.procesando);

    try {
      // Simular llamada a API
      await Future.delayed(const Duration(seconds: 2));

      final reserva = Reserva(
        id: _generarId(),
        codigoReserva: _generarCodigoReserva(),
        stockInfo: stockInfo,
        nombreContacto: nombreContacto,
        telefonoContacto: telefonoContacto,
        horaRetiro: horaRetiro,
        creadaEn: DateTime.now(),
        expiraEn: horaRetiro.add(const Duration(hours: 2)),
        status: ReservaStatus.confirmada,
        cantidad: cantidad,
        precioTotal: stockInfo.precio * cantidad,
      );

      state = state.copyWith(
        status: ReserveFlowStatus.confirmado,
        reserva: reserva,
      );
    } catch (e) {
      state = state.copyWith(
        status: ReserveFlowStatus.error,
        errorMessage: 'Error al crear la reserva: $e',
      );
    }
  }

  /// Cancela la reserva actual
  Future<void> cancelarReserva() async {
    if (state.reserva == null) return;

    state = state.copyWith(status: ReserveFlowStatus.procesando);

    try {
      // Simular llamada a API
      await Future.delayed(const Duration(seconds: 1));

      state = state.copyWith(
        status: ReserveFlowStatus.inicial,
        reserva: null,
      );
      _ref.read(stockInfoSeleccionadoProvider.notifier).state = null;
    } catch (e) {
      state = state.copyWith(
        status: ReserveFlowStatus.error,
        errorMessage: 'Error al cancelar la reserva: $e',
      );
    }
  }

  /// Actualiza el estado de la reserva a "en camino"
  void marcarEnCamino() {
    if (state.reserva == null) return;

    state = state.copyWith(
      reserva: state.reserva!.copyWith(status: ReservaStatus.enCamino),
    );
  }

  /// Marca la reserva como completada
  void marcarCompletada() {
    if (state.reserva == null) return;

    state = state.copyWith(
      reserva: state.reserva!.copyWith(status: ReservaStatus.completada),
    );
  }

  /// Resetea el estado del provider
  void reset() {
    _ref.read(stockInfoSeleccionadoProvider.notifier).state = null;
    state = const ReserveState();
  }

  /// Genera un ID único
  String _generarId() {
    return 'RSV-${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Genera un código de reserva amigable (6 caracteres)
  String _generarCodigoReserva() {
    const caracteres = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        6,
        (_) => caracteres.codeUnitAt(random.nextInt(caracteres.length)),
      ),
    );
  }
}

/// Provider para obtener la reserva activa (si existe)
final reservaActivaProvider = Provider<Reserva?>((ref) {
  final state = ref.watch(reserveProvider);
  if (state.reserva?.status.esActiva == true) {
    return state.reserva;
  }
  return null;
});

/// Provider para verificar si hay una reserva pendiente de validación
final reservaPendienteValidacionProvider = Provider<Reserva?>((ref) {
  final state = ref.watch(reserveProvider);
  if (state.reserva?.status == ReservaStatus.completada) {
    return state.reserva;
  }
  return null;
});
