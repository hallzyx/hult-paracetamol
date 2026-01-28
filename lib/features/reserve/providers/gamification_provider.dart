import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genericos_app/features/reserve/domain/entities/gamification.dart';
import 'package:genericos_app/core/services/storage_service.dart';

/// Provider principal para el perfil de gamificación con persistencia
final gamificationProvider =
    StateNotifierProvider<GamificationNotifier, GamificationProfile>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return GamificationNotifier(storage);
});

/// Notifier que maneja el estado del perfil de gamificación con persistencia
class GamificationNotifier extends StateNotifier<GamificationProfile> {
  final StorageService _storage;

  GamificationNotifier(this._storage)
      : super(const GamificationProfile(usuarioId: 'user_001')) {
    _loadFromStorage();
  }

  /// Carga el perfil desde el almacenamiento local
  void _loadFromStorage() {
    final savedProfile = _storage.getGamificationProfile();
    if (savedProfile != null) {
      state = _profileFromJson(savedProfile);
    }
  }

  /// Persiste el perfil actual
  Future<void> _persist() async {
    await _storage.saveGamificationProfile(_profileToJson(state));
  }

  /// Convierte el perfil a JSON para persistencia
  Map<String, dynamic> _profileToJson(GamificationProfile profile) {
    return {
      'usuarioId': profile.usuarioId,
      'puntosTotal': profile.puntosTotal,
      'puntosEsteMes': profile.puntosEsteMes,
      'badgesDesbloqueados':
          profile.badgesDesbloqueados.map((b) => b.index).toList(),
      'validacionesRealizadas': profile.validacionesRealizadas,
      'reportesEnviados': profile.reportesEnviados,
      'impactoPersonas': profile.impactoPersonas,
      'nivel': profile.nivel.index,
    };
  }

  /// Crea un perfil desde JSON
  GamificationProfile _profileFromJson(Map<String, dynamic> json) {
    return GamificationProfile(
      usuarioId: json['usuarioId'] as String,
      puntosTotal: json['puntosTotal'] as int,
      puntosEsteMes: json['puntosEsteMes'] as int,
      badgesDesbloqueados: (json['badgesDesbloqueados'] as List)
          .map((i) => Badge.values[i as int])
          .toList(),
      validacionesRealizadas: json['validacionesRealizadas'] as int,
      reportesEnviados: json['reportesEnviados'] as int,
      impactoPersonas: json['impactoPersonas'] as int,
      nivel: NivelUsuario.values[json['nivel'] as int],
    );
  }

  /// Agrega puntos por una validación realizada
  void agregarValidacion({
    required int puntos,
    bool tieneProblemas = false,
  }) {
    // Incrementar validaciones y reportes si aplica
    var nuevoProfile = state.copyWith(
      validacionesRealizadas: state.validacionesRealizadas + 1,
      reportesEnviados:
          tieneProblemas ? state.reportesEnviados + 1 : state.reportesEnviados,
    );

    // Agregar puntos (también actualiza nivel)
    nuevoProfile = nuevoProfile.agregarPuntos(puntos);

    state = nuevoProfile;
    _persist();
  }

  /// Agrega puntos directamente
  void agregarPuntos(int puntos) {
    state = state.agregarPuntos(puntos);
    _persist();
  }

  /// Intenta desbloquear un badge si cumple requisitos
  bool intentarDesbloquearBadge(Badge badge) {
    if (state.badgesDesbloqueados.contains(badge)) {
      return false; // Ya lo tiene
    }

    bool cumpleRequisitos = false;

    switch (badge) {
      case Badge.verificador:
        cumpleRequisitos = state.validacionesRealizadas >= 1;
        break;
      case Badge.experto:
        cumpleRequisitos = state.puntosTotal >= 100;
        break;
      case Badge.defensorComunidad:
        cumpleRequisitos = state.puntosTotal >= 500;
        break;
      case Badge.cazadorPrecios:
        cumpleRequisitos = state.reportesEnviados >= 10;
        break;
      case Badge.influencer:
        cumpleRequisitos = state.impactoPersonas >= 500;
        break;
    }

    if (cumpleRequisitos) {
      state = state.desbloquearBadge(badge);
      _persist();
      return true;
    }

    return false;
  }

  /// Incrementa el contador de personas impactadas
  void incrementarImpacto(int personas) {
    state = state.copyWith(
      impactoPersonas: state.impactoPersonas + personas,
    );

    // Verificar badge de influencer
    intentarDesbloquearBadge(Badge.influencer);
  }

  /// Resetea puntos del mes (para llamar al inicio de cada mes)
  void resetearPuntosMensuales() {
    state = state.copyWith(puntosEsteMes: 0);
    _persist();
  }

  /// Carga perfil desde storage/API (para persistencia)
  void cargarPerfil(GamificationProfile perfil) {
    state = perfil;
    _persist();
  }
}

/// Provider para obtener el nivel actual del usuario
final nivelUsuarioProvider = Provider<NivelUsuario>((ref) {
  return ref.watch(gamificationProvider).nivel;
});

/// Provider para obtener los puntos totales
final puntosTotalesProvider = Provider<int>((ref) {
  return ref.watch(gamificationProvider).puntosTotal;
});

/// Provider para obtener el progreso hacia el siguiente nivel (0.0 - 1.0)
final progresoNivelProvider = Provider<double>((ref) {
  return ref.watch(gamificationProvider).progresoNivel;
});

/// Provider para obtener los badges desbloqueados
final badgesDesbloqueadosProvider = Provider<List<Badge>>((ref) {
  return ref.watch(gamificationProvider).badgesDesbloqueados;
});

/// Provider para obtener el siguiente badge a desbloquear
final siguienteBadgeProvider = Provider<Badge?>((ref) {
  return ref.watch(gamificationProvider).siguienteBadge;
});

/// Provider para verificar si un badge específico está desbloqueado
final badgeDesbloqueadoProvider = Provider.family<bool, Badge>((ref, badge) {
  return ref.watch(gamificationProvider).badgesDesbloqueados.contains(badge);
});

/// Provider para las estadísticas del usuario
final estadisticasUsuarioProvider = Provider<Map<String, int>>((ref) {
  final profile = ref.watch(gamificationProvider);
  return {
    'validaciones': profile.validacionesRealizadas,
    'reportes': profile.reportesEnviados,
    'impacto': profile.impactoPersonas,
    'puntos_mes': profile.puntosEsteMes,
    'puntos_total': profile.puntosTotal,
  };
});

/// Provider para el ranking mensual (mockup - en producción vendría del backend)
final rankingMensualProvider = FutureProvider<List<RankingEntry>>((ref) async {
  // Simular llamada a API
  await Future.delayed(const Duration(milliseconds: 500));

  return [
    const RankingEntry(
        posicion: 1,
        nombre: 'María G.',
        puntos: 450,
        nivel: NivelUsuario.guardian),
    const RankingEntry(
        posicion: 2,
        nombre: 'Carlos R.',
        puntos: 380,
        nivel: NivelUsuario.experto),
    const RankingEntry(
        posicion: 3,
        nombre: 'Ana P.',
        puntos: 320,
        nivel: NivelUsuario.experto),
    const RankingEntry(
        posicion: 4,
        nombre: 'Luis M.',
        puntos: 280,
        nivel: NivelUsuario.contribuidor),
    const RankingEntry(
        posicion: 5,
        nombre: 'Sofia T.',
        puntos: 250,
        nivel: NivelUsuario.contribuidor),
  ];
});

/// Entrada en el ranking mensual
class RankingEntry {
  final int posicion;
  final String nombre;
  final int puntos;
  final NivelUsuario nivel;

  const RankingEntry({
    required this.posicion,
    required this.nombre,
    required this.puntos,
    required this.nivel,
  });
}

/// Provider para notificaciones de badges (últimos badges desbloqueados)
final badgeRecienDesbloqueadoProvider = StateProvider<Badge?>((ref) => null);

/// Extension para mostrar notificaciones de badges
extension GamificationNotifierX on GamificationNotifier {
  /// Desbloquea badge y notifica
  bool desbloquearYNotificar(Badge badge, WidgetRef widgetRef) {
    final desbloqueado = intentarDesbloquearBadge(badge);
    if (desbloqueado) {
      widgetRef.read(badgeRecienDesbloqueadoProvider.notifier).state = badge;
    }
    return desbloqueado;
  }
}
