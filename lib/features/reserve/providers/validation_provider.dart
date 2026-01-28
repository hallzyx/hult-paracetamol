import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genericos_app/features/reserve/domain/entities/validacion.dart';
import 'package:genericos_app/features/reserve/domain/entities/gamification.dart';
import 'package:genericos_app/features/pharmacy/domain/entities/farmacia.dart';
import 'package:genericos_app/features/scan/domain/entities/medicamento.dart';
import 'package:genericos_app/features/reserve/providers/gamification_provider.dart';

/// Provider principal para el flujo de validación post-compra
final validationProvider =
    StateNotifierProvider<ValidationNotifier, ValidationState>((ref) {
  return ValidationNotifier(ref);
});

/// Notifier que maneja el estado del flujo de validación
class ValidationNotifier extends StateNotifier<ValidationState> {
  final Ref _ref;

  ValidationNotifier(this._ref) : super(const ValidationState());

  /// Inicia el flujo de validación
  void iniciarValidacion({
    required Farmacia farmacia,
    required Medicamento medicamento,
    String? reservaId,
  }) {
    state = state.copyWith(
      status: ValidationFlowStatus.seleccionandoResultado,
      validacion: Validacion(
        id: 'VAL-${DateTime.now().millisecondsSinceEpoch}',
        reservaId: reservaId,
        farmacia: farmacia,
        medicamento: medicamento,
        fechaVisita: DateTime.now(),
        creadaEn: DateTime.now(),
        resultado: ValidacionResultado.exito, // Default
      ),
    );
  }

  /// Usuario indica que todo estuvo bien
  void marcarExito() {
    if (state.validacion == null) return;

    state = state.copyWith(
      status: ValidationFlowStatus.calificando,
      validacion: state.validacion!.copyWith(
        resultado: ValidacionResultado.exito,
      ),
    );
  }

  /// Usuario indica que hubo problemas
  void marcarProblema() {
    if (state.validacion == null) return;

    state = state.copyWith(
      status: ValidationFlowStatus.reportandoProblema,
      validacion: state.validacion!.copyWith(
        resultado: ValidacionResultado.problemaReportado,
      ),
    );
  }

  /// Agrega problemas reportados
  void agregarProblemas(List<ProblemaReportado> problemas) {
    if (state.validacion == null) return;

    state = state.copyWith(
      validacion: state.validacion!.copyWith(problemas: problemas),
    );
  }

  /// Agrega comentario adicional
  void agregarComentario(String comentario) {
    if (state.validacion == null) return;

    state = state.copyWith(
      validacion: state.validacion!.copyWith(comentario: comentario),
    );
  }

  /// Agrega URL de foto de evidencia
  void agregarFotoEvidencia(String url) {
    if (state.validacion == null) return;

    state = state.copyWith(
      validacion: state.validacion!.copyWith(fotoEvidenciaUrl: url),
    );
  }

  /// Agrega calificación (1-5 estrellas)
  void agregarRating(int rating) {
    if (state.validacion == null) return;

    state = state.copyWith(
      validacion: state.validacion!.copyWith(rating: rating.clamp(1, 5)),
    );
  }

  /// Avanza a la pantalla de calificación
  void avanzarACalificacion() {
    state = state.copyWith(status: ValidationFlowStatus.calificando);
  }

  /// Envía la validación
  Future<void> enviarValidacion() async {
    if (state.validacion == null) return;

    state = state.copyWith(status: ValidationFlowStatus.enviando);

    try {
      // Simular llamada a API
      await Future.delayed(const Duration(seconds: 1));

      // Calcular puntos ganados
      final tieneEvidencia = state.validacion!.fotoEvidenciaUrl != null;
      final esViolacion =
          state.validacion!.problemas.any((p) => p.esViolacionLey);

      final puntosGanados = Validacion.calcularPuntos(
        resultado: state.validacion!.resultado,
        tieneEvidencia: tieneEvidencia,
        esViolacionLey: esViolacion,
      );

      // Actualizar validación con puntos
      final validacionFinal = state.validacion!.copyWith(
        puntosGanados: puntosGanados,
      );

      // Actualizar gamification profile
      _ref.read(gamificationProvider.notifier).agregarValidacion(
            puntos: puntosGanados,
            tieneProblemas: state.validacion!.resultado ==
                ValidacionResultado.problemaReportado,
          );

      // Verificar badges desbloqueados
      _verificarBadges();

      state = state.copyWith(
        status: ValidationFlowStatus.completado,
        validacion: validacionFinal,
      );
    } catch (e) {
      state = state.copyWith(
        status: ValidationFlowStatus.error,
        errorMessage: 'Error al enviar la validación: $e',
      );
    }
  }

  /// Verifica y desbloquea badges correspondientes
  void _verificarBadges() {
    final gamificationNotifier = _ref.read(gamificationProvider.notifier);

    // Badge: Verificador (primera validación)
    gamificationNotifier.intentarDesbloquearBadge(Badge.verificador);

    // Badge: Experto (100 puntos)
    gamificationNotifier.intentarDesbloquearBadge(Badge.experto);

    // Badge: Defensor de la Comunidad (500 puntos)
    gamificationNotifier.intentarDesbloquearBadge(Badge.defensorComunidad);
  }

  /// Resetea el estado del provider
  void reset() {
    state = const ValidationState();
  }
}

/// Provider para obtener el historial de validaciones (mockup)
final historialValidacionesProvider = Provider<List<Validacion>>((ref) {
  // En producción, esto vendría de un repository/API
  return [];
});

/// Provider que expone los puntos ganados de la última validación
final puntosUltimaValidacionProvider = Provider<int>((ref) {
  final state = ref.watch(validationProvider);
  if (state.status == ValidationFlowStatus.completado &&
      state.validacion != null) {
    return state.validacion!.puntosGanados;
  }
  return 0;
});

/// Provider para saber si el usuario puede hacer una validación
/// (tiene una reserva completada reciente)
final puedeValidarProvider = Provider<bool>((ref) {
  // En producción: verificar si hay reservas completadas sin validar
  // Por ahora, siempre permitimos validar
  return true;
});
