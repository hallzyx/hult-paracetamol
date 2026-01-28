import 'package:genericos_app/features/pharmacy/domain/entities/stock_info.dart';

/// Entidad de Reserva
/// Representa una reserva de medicamento en una farmacia
class Reserva {
  final String id;
  final String codigoReserva;
  final StockInfo stockInfo;
  final String nombreContacto;
  final String telefonoContacto;
  final DateTime horaRetiro;
  final DateTime creadaEn;
  final DateTime expiraEn;
  final ReservaStatus status;
  final int cantidad;
  final double precioTotal;

  const Reserva({
    required this.id,
    required this.codigoReserva,
    required this.stockInfo,
    required this.nombreContacto,
    required this.telefonoContacto,
    required this.horaRetiro,
    required this.creadaEn,
    required this.expiraEn,
    this.status = ReservaStatus.pendiente,
    this.cantidad = 1,
    required this.precioTotal,
  });

  /// Verifica si la reserva ha expirado
  bool get haExpirado => DateTime.now().isAfter(expiraEn);

  /// Tiempo restante hasta expiración
  Duration get tiempoRestante {
    final ahora = DateTime.now();
    if (ahora.isAfter(expiraEn)) return Duration.zero;
    return expiraEn.difference(ahora);
  }

  /// Hora de retiro formateada
  String get horaRetiroFormateada {
    final hora = horaRetiro.hour.toString().padLeft(2, '0');
    final minuto = horaRetiro.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  Reserva copyWith({
    String? id,
    String? codigoReserva,
    StockInfo? stockInfo,
    String? nombreContacto,
    String? telefonoContacto,
    DateTime? horaRetiro,
    DateTime? creadaEn,
    DateTime? expiraEn,
    ReservaStatus? status,
    int? cantidad,
    double? precioTotal,
  }) {
    return Reserva(
      id: id ?? this.id,
      codigoReserva: codigoReserva ?? this.codigoReserva,
      stockInfo: stockInfo ?? this.stockInfo,
      nombreContacto: nombreContacto ?? this.nombreContacto,
      telefonoContacto: telefonoContacto ?? this.telefonoContacto,
      horaRetiro: horaRetiro ?? this.horaRetiro,
      creadaEn: creadaEn ?? this.creadaEn,
      expiraEn: expiraEn ?? this.expiraEn,
      status: status ?? this.status,
      cantidad: cantidad ?? this.cantidad,
      precioTotal: precioTotal ?? this.precioTotal,
    );
  }
}

/// Estados posibles de una reserva
enum ReservaStatus {
  pendiente,
  confirmada,
  enCamino, // Usuario va hacia la farmacia
  completada,
  expirada,
  cancelada,
}

extension ReservaStatusX on ReservaStatus {
  String get label {
    switch (this) {
      case ReservaStatus.pendiente:
        return 'Pendiente';
      case ReservaStatus.confirmada:
        return 'Confirmada';
      case ReservaStatus.enCamino:
        return 'En camino';
      case ReservaStatus.completada:
        return 'Completada';
      case ReservaStatus.expirada:
        return 'Expirada';
      case ReservaStatus.cancelada:
        return 'Cancelada';
    }
  }

  String get icono {
    switch (this) {
      case ReservaStatus.pendiente:
        return '⏳';
      case ReservaStatus.confirmada:
        return '✅';
      case ReservaStatus.enCamino:
        return '🚶';
      case ReservaStatus.completada:
        return '🎉';
      case ReservaStatus.expirada:
        return '⌛';
      case ReservaStatus.cancelada:
        return '❌';
    }
  }

  bool get esActiva =>
      this == ReservaStatus.pendiente ||
      this == ReservaStatus.confirmada ||
      this == ReservaStatus.enCamino;
}

/// Estado del proceso de reserva
enum ReserveFlowStatus {
  inicial,
  ingresandoDatos,
  seleccionandoHora,
  procesando,
  confirmado,
  error,
}

/// Estado del provider de reserva
class ReserveState {
  final ReserveFlowStatus status;
  final Reserva? reserva;
  final String? errorMessage;
  final List<DateTime> horariosDisponibles;

  const ReserveState({
    this.status = ReserveFlowStatus.inicial,
    this.reserva,
    this.errorMessage,
    this.horariosDisponibles = const [],
  });

  ReserveState copyWith({
    ReserveFlowStatus? status,
    Reserva? reserva,
    String? errorMessage,
    List<DateTime>? horariosDisponibles,
  }) {
    return ReserveState(
      status: status ?? this.status,
      reserva: reserva ?? this.reserva,
      errorMessage: errorMessage ?? this.errorMessage,
      horariosDisponibles: horariosDisponibles ?? this.horariosDisponibles,
    );
  }

  bool get isLoading => status == ReserveFlowStatus.procesando;
  bool get isConfirmed => status == ReserveFlowStatus.confirmado;
  bool get hasError => status == ReserveFlowStatus.error;
}
