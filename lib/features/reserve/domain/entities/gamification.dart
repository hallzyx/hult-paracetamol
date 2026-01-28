/// Perfil de Gamificación del usuario
/// Sistema de puntos y badges para incentivar validaciones
class GamificationProfile {
  final String usuarioId;
  final int puntosTotal;
  final int puntosEsteMes;
  final List<Badge> badgesDesbloqueados;
  final int validacionesRealizadas;
  final int reportesEnviados;
  final int impactoPersonas; // Cuántas personas vieron sus reportes
  final NivelUsuario nivel;

  const GamificationProfile({
    required this.usuarioId,
    this.puntosTotal = 0,
    this.puntosEsteMes = 0,
    this.badgesDesbloqueados = const [],
    this.validacionesRealizadas = 0,
    this.reportesEnviados = 0,
    this.impactoPersonas = 0,
    this.nivel = NivelUsuario.novato,
  });

  /// Progreso hacia el siguiente nivel (0.0 - 1.0)
  double get progresoNivel {
    final puntosParaSiguiente = nivel.puntosParaSiguiente;
    if (puntosParaSiguiente == null) return 1.0; // Ya es max nivel

    final puntosBase = nivel.puntosMinimos;
    final puntosEnNivel = puntosTotal - puntosBase;
    final puntosNecesarios = puntosParaSiguiente - puntosBase;

    return (puntosEnNivel / puntosNecesarios).clamp(0.0, 1.0);
  }

  /// Siguiente badge a desbloquear
  Badge? get siguienteBadge {
    for (final badge in Badge.values) {
      if (!badgesDesbloqueados.contains(badge)) {
        if (_cumpleRequisitosBadge(badge)) {
          return badge;
        }
      }
    }
    return null;
  }

  bool _cumpleRequisitosBadge(Badge badge) {
    switch (badge) {
      case Badge.verificador:
        return validacionesRealizadas >= 1;
      case Badge.experto:
        return puntosTotal >= 100;
      case Badge.defensorComunidad:
        return puntosTotal >= 500;
      case Badge.cazadorPrecios:
        return reportesEnviados >= 10;
      case Badge.influencer:
        return impactoPersonas >= 500;
    }
  }

  GamificationProfile copyWith({
    String? usuarioId,
    int? puntosTotal,
    int? puntosEsteMes,
    List<Badge>? badgesDesbloqueados,
    int? validacionesRealizadas,
    int? reportesEnviados,
    int? impactoPersonas,
    NivelUsuario? nivel,
  }) {
    return GamificationProfile(
      usuarioId: usuarioId ?? this.usuarioId,
      puntosTotal: puntosTotal ?? this.puntosTotal,
      puntosEsteMes: puntosEsteMes ?? this.puntosEsteMes,
      badgesDesbloqueados: badgesDesbloqueados ?? this.badgesDesbloqueados,
      validacionesRealizadas:
          validacionesRealizadas ?? this.validacionesRealizadas,
      reportesEnviados: reportesEnviados ?? this.reportesEnviados,
      impactoPersonas: impactoPersonas ?? this.impactoPersonas,
      nivel: nivel ?? this.nivel,
    );
  }

  /// Agrega puntos y actualiza nivel si corresponde
  GamificationProfile agregarPuntos(int puntos) {
    final nuevoTotal = puntosTotal + puntos;
    final nuevoMes = puntosEsteMes + puntos;

    // Calcular nuevo nivel
    NivelUsuario nuevoNivel = nivel;
    for (final n in NivelUsuario.values.reversed) {
      if (nuevoTotal >= n.puntosMinimos) {
        nuevoNivel = n;
        break;
      }
    }

    return copyWith(
      puntosTotal: nuevoTotal,
      puntosEsteMes: nuevoMes,
      nivel: nuevoNivel,
    );
  }

  /// Desbloquea un badge
  GamificationProfile desbloquearBadge(Badge badge) {
    if (badgesDesbloqueados.contains(badge)) return this;
    return copyWith(badgesDesbloqueados: [...badgesDesbloqueados, badge]);
  }
}

/// Niveles de usuario
enum NivelUsuario { novato, contribuidor, experto, guardian, leyenda }

extension NivelUsuarioX on NivelUsuario {
  String get nombre {
    switch (this) {
      case NivelUsuario.novato:
        return 'Novato';
      case NivelUsuario.contribuidor:
        return 'Contribuidor';
      case NivelUsuario.experto:
        return 'Experto';
      case NivelUsuario.guardian:
        return 'Guardián';
      case NivelUsuario.leyenda:
        return 'Leyenda';
    }
  }

  String get icono {
    switch (this) {
      case NivelUsuario.novato:
        return '🌱';
      case NivelUsuario.contribuidor:
        return '⭐';
      case NivelUsuario.experto:
        return '🏆';
      case NivelUsuario.guardian:
        return '🛡️';
      case NivelUsuario.leyenda:
        return '👑';
    }
  }

  int get puntosMinimos {
    switch (this) {
      case NivelUsuario.novato:
        return 0;
      case NivelUsuario.contribuidor:
        return 50;
      case NivelUsuario.experto:
        return 200;
      case NivelUsuario.guardian:
        return 500;
      case NivelUsuario.leyenda:
        return 1000;
    }
  }

  int? get puntosParaSiguiente {
    switch (this) {
      case NivelUsuario.novato:
        return 50;
      case NivelUsuario.contribuidor:
        return 200;
      case NivelUsuario.experto:
        return 500;
      case NivelUsuario.guardian:
        return 1000;
      case NivelUsuario.leyenda:
        return null; // Max level
    }
  }
}

/// Badges desbloqueables
enum Badge {
  verificador, // Primera validación
  experto, // 100 puntos
  defensorComunidad, // 500 puntos
  cazadorPrecios, // 10 reportes de precios
  influencer, // 500 personas impactadas
}

extension BadgeX on Badge {
  String get nombre {
    switch (this) {
      case Badge.verificador:
        return 'Verificador';
      case Badge.experto:
        return 'Experto';
      case Badge.defensorComunidad:
        return 'Defensor de la Comunidad';
      case Badge.cazadorPrecios:
        return 'Cazador de Precios';
      case Badge.influencer:
        return 'Influencer';
    }
  }

  /// Nombre corto para mostrar en tarjetas compactas
  String get nombreCorto {
    switch (this) {
      case Badge.verificador:
        return 'Verificado';
      case Badge.experto:
        return 'Experto';
      case Badge.defensorComunidad:
        return 'Defensor';
      case Badge.cazadorPrecios:
        return 'Cazador';
      case Badge.influencer:
        return 'Influencer';
    }
  }

  String get descripcion {
    switch (this) {
      case Badge.verificador:
        return 'Completaste tu primera validación';
      case Badge.experto:
        return 'Alcanzaste 100 puntos';
      case Badge.defensorComunidad:
        return 'Alcanzaste 500 puntos';
      case Badge.cazadorPrecios:
        return 'Reportaste 10 diferencias de precio';
      case Badge.influencer:
        return '500 personas vieron tus reportes';
    }
  }

  String get icono {
    switch (this) {
      case Badge.verificador:
        return '🛡️';
      case Badge.experto:
        return '🏆';
      case Badge.defensorComunidad:
        return '👑';
      case Badge.cazadorPrecios:
        return '💰';
      case Badge.influencer:
        return '📢';
    }
  }

  int get puntosRequeridos {
    switch (this) {
      case Badge.verificador:
        return 0; // Solo 1 validación
      case Badge.experto:
        return 100;
      case Badge.defensorComunidad:
        return 500;
      case Badge.cazadorPrecios:
        return 0; // 10 reportes
      case Badge.influencer:
        return 0; // 500 impactados
    }
  }
}
