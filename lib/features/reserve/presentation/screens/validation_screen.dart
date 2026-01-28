import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:genericos_app/core/constants/colors.dart';
import 'package:genericos_app/features/reserve/domain/entities/validacion.dart';
import 'package:genericos_app/features/reserve/domain/entities/reserva.dart';
import 'package:genericos_app/features/reserve/providers/validation_provider.dart';
import 'package:genericos_app/features/reserve/providers/gamification_provider.dart';
import 'package:genericos_app/features/pharmacy/domain/entities/farmacia.dart';
import 'package:genericos_app/features/scan/domain/entities/medicamento.dart';

/// Pantalla de Validación Post-Compra
/// Quick validation de 2 pasos: Resultado + Rating/Reporte
class ValidationScreen extends ConsumerStatefulWidget {
  final Reserva? reserva;
  final Farmacia? farmacia;
  final Medicamento? medicamento;

  const ValidationScreen({
    super.key,
    this.reserva,
    this.farmacia,
    this.medicamento,
  });

  @override
  ConsumerState<ValidationScreen> createState() => _ValidationScreenState();
}

class _ValidationScreenState extends ConsumerState<ValidationScreen> {
  int _rating = 0;
  final List<ProblemaReportado> _problemasSeleccionados = [];
  final _comentarioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _iniciarValidacion();
  }

  void _iniciarValidacion() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final farmacia = widget.reserva?.stockInfo.farmacia ?? widget.farmacia;
      final medicamento =
          widget.reserva?.stockInfo.medicamento ?? widget.medicamento;

      if (farmacia != null && medicamento != null) {
        ref.read(validationProvider.notifier).iniciarValidacion(
              farmacia: farmacia,
              medicamento: medicamento,
              reservaId: widget.reserva?.id,
            );
      }
    });
  }

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(validationProvider);
    final gamificationProfile = ref.watch(gamificationProvider);

    // Escuchar cambios para navegación
    ref.listen<ValidationState>(validationProvider, (previous, next) {
      if (next.status == ValidationFlowStatus.completado) {
        _mostrarResultadoExito(next.validacion!.puntosGanados);
      } else if (next.status == ValidationFlowStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage ?? 'Error al enviar validación'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Validar experiencia'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            ref.read(validationProvider.notifier).reset();
            context.go('/');
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con puntos actuales
            _PuntosHeader(puntos: gamificationProfile.puntosTotal),
            const SizedBox(height: 32),

            // Paso 1: Pregunta principal
            if (validationState.status ==
                ValidationFlowStatus.seleccionandoResultado)
              _PasoResultado(
                onExito: () {
                  ref.read(validationProvider.notifier).marcarExito();
                },
                onProblema: () {
                  ref.read(validationProvider.notifier).marcarProblema();
                },
              ),

            // Paso 2a: Rating (si todo estuvo bien)
            if (validationState.status == ValidationFlowStatus.calificando)
              _PasoRating(
                rating: _rating,
                onRatingChanged: (value) => setState(() => _rating = value),
                onEnviar: _enviarValidacionExitosa,
                isLoading: validationState.isLoading,
              ),

            // Paso 2b: Reporte de problemas
            if (validationState.status ==
                ValidationFlowStatus.reportandoProblema)
              _PasoReporteProblema(
                problemasSeleccionados: _problemasSeleccionados,
                comentarioController: _comentarioController,
                onProblemaToggle: (problema) {
                  setState(() {
                    if (_problemasSeleccionados.contains(problema)) {
                      _problemasSeleccionados.remove(problema);
                    } else {
                      _problemasSeleccionados.add(problema);
                    }
                  });
                },
                onEnviar: _enviarReporteProblema,
                isLoading: validationState.isLoading,
              ),

            // Paso completado
            if (validationState.status == ValidationFlowStatus.completado)
              _PasoCompletado(
                validacion: validationState.validacion!,
                onContinuar: () {
                  ref.read(validationProvider.notifier).reset();
                  context.go('/');
                },
              ),
          ],
        ),
      ),
    );
  }

  void _enviarValidacionExitosa() {
    ref.read(validationProvider.notifier).agregarRating(_rating);
    ref.read(validationProvider.notifier).enviarValidacion();
  }

  void _enviarReporteProblema() {
    if (_problemasSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona al menos un problema'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    ref
        .read(validationProvider.notifier)
        .agregarProblemas(_problemasSeleccionados);
    if (_comentarioController.text.isNotEmpty) {
      ref
          .read(validationProvider.notifier)
          .agregarComentario(_comentarioController.text);
    }
    ref.read(validationProvider.notifier).enviarValidacion();
  }

  void _mostrarResultadoExito(int puntos) {
    // El estado se actualiza y mostrará _PasoCompletado
  }
}

/// Header con puntos actuales del usuario
class _PuntosHeader extends StatelessWidget {
  final int puntos;

  const _PuntosHeader({required this.puntos});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.stars, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tus puntos',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
              ),
              Text(
                '$puntos pts',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '+10 pts base',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paso 1: Pregunta principal sobre el resultado
class _PasoResultado extends StatelessWidget {
  final VoidCallback onExito;
  final VoidCallback onProblema;

  const _PasoResultado({
    required this.onExito,
    required this.onProblema,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Encontraste el medicamento?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Tu respuesta ayuda a otros pacientes',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),

        // Botón: Todo bien
        _OpcionCard(
          icon: Icons.check_circle,
          iconColor: AppColors.success,
          titulo: 'Sí, todo bien',
          subtitulo: 'Encontré el medicamento sin problemas',
          onTap: onExito,
        ),
        const SizedBox(height: 16),

        // Botón: Tuve problemas
        _OpcionCard(
          icon: Icons.error,
          iconColor: AppColors.error,
          titulo: 'Tuve problemas',
          subtitulo: 'No encontré el medicamento o hubo inconvenientes',
          onTap: onProblema,
        ),
      ],
    );
  }
}

/// Card de opción seleccionable
class _OpcionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  const _OpcionCard({
    required this.icon,
    required this.iconColor,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitulo,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paso 2a: Calificación con estrellas
class _PasoRating extends StatelessWidget {
  final int rating;
  final ValueChanged<int> onRatingChanged;
  final VoidCallback onEnviar;
  final bool isLoading;

  const _PasoRating({
    required this.rating,
    required this.onRatingChanged,
    required this.onEnviar,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Cómo calificarías tu experiencia?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Tu opinión ayuda a mejorar el servicio',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 32),

        // Estrellas
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starNumber = index + 1;
              return GestureDetector(
                onTap: () => onRatingChanged(starNumber),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    starNumber <= rating ? Icons.star : Icons.star_border,
                    size: 48,
                    color: starNumber <= rating
                        ? AppColors.warning
                        : AppColors.textMuted,
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),

        // Etiqueta de rating
        Center(
          child: Text(
            _getRatingLabel(rating),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: rating > 0 ? AppColors.primary : AppColors.textMuted,
                ),
          ),
        ),
        const SizedBox(height: 48),

        // Botón enviar
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: rating > 0 && !isLoading ? onEnviar : null,
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Enviar calificación'),
          ),
        ),
      ],
    );
  }

  String _getRatingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Muy malo';
      case 2:
        return 'Malo';
      case 3:
        return 'Regular';
      case 4:
        return 'Bueno';
      case 5:
        return 'Excelente';
      default:
        return 'Selecciona una calificación';
    }
  }
}

/// Paso 2b: Reporte de problemas
class _PasoReporteProblema extends StatelessWidget {
  final List<ProblemaReportado> problemasSeleccionados;
  final TextEditingController comentarioController;
  final ValueChanged<ProblemaReportado> onProblemaToggle;
  final VoidCallback onEnviar;
  final bool isLoading;

  const _PasoReporteProblema({
    required this.problemasSeleccionados,
    required this.comentarioController,
    required this.onProblemaToggle,
    required this.onEnviar,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Qué problema tuviste?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Selecciona todas las opciones que apliquen',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),

        // Lista de problemas
        ...ProblemaReportado.values.map((problema) {
          final isSelected = problemasSeleccionados.contains(problema);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ProblemaCheckbox(
              problema: problema,
              isSelected: isSelected,
              onTap: () => onProblemaToggle(problema),
            ),
          );
        }),
        const SizedBox(height: 16),

        // Campo de comentario adicional
        TextField(
          controller: comentarioController,
          decoration: const InputDecoration(
            labelText: 'Comentario adicional (opcional)',
            hintText: 'Cuéntanos más detalles...',
            alignLabelWithHint: true,
          ),
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 24),

        // Nota sobre bonus por reporte
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.successLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline,
                  color: AppColors.success, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tu reporte puede otorgarte hasta +25 puntos extra si ayuda a detectar incumplimientos.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.successDark,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Botón enviar
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: !isLoading ? onEnviar : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Enviar reporte'),
          ),
        ),
      ],
    );
  }
}

/// Checkbox de problema
class _ProblemaCheckbox extends StatelessWidget {
  final ProblemaReportado problema;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProblemaCheckbox({
    required this.problema,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.errorLight : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.error : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(problema.icono, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      problema.label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: isSelected ? AppColors.error : null,
                          ),
                    ),
                    if (problema.esViolacionLey)
                      Text(
                        'Posible violación de RM 220-2024-MINSA',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
                      ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected ? AppColors.error : AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paso final: Completado con puntos ganados
class _PasoCompletado extends StatelessWidget {
  final Validacion validacion;
  final VoidCallback onContinuar;

  const _PasoCompletado({
    required this.validacion,
    required this.onContinuar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 48),

        // Animación de puntos (simplificada)
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.successLight,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.celebration,
                    size: 32, color: AppColors.success),
                const SizedBox(height: 4),
                Text(
                  '+${validacion.puntosGanados}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  'puntos',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),

        Text(
          '¡Gracias por tu validación!',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Tu reporte ayuda a otros pacientes a encontrar medicamentos genéricos de calidad.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 48),

        // Resumen de puntos
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _PuntosFila(
                concepto: 'Validación base',
                puntos: 10,
              ),
              if (validacion.fotoEvidenciaUrl != null)
                const _PuntosFila(
                  concepto: 'Bonus por foto',
                  puntos: 15,
                ),
              if (validacion.problemas.any((p) => p.esViolacionLey))
                const _PuntosFila(
                  concepto: 'Bonus por reporte',
                  puntos: 25,
                ),
              const Divider(height: 24),
              _PuntosFila(
                concepto: 'Total ganado',
                puntos: validacion.puntosGanados,
                isTotal: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onContinuar,
            child: const Text('Continuar'),
          ),
        ),
      ],
    );
  }
}

/// Fila de resumen de puntos
class _PuntosFila extends StatelessWidget {
  final String concepto;
  final int puntos;
  final bool isTotal;

  const _PuntosFila({
    required this.concepto,
    required this.puntos,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            concepto,
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium
                : Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            '+$puntos pts',
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    )
                : Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.success,
                    ),
          ),
        ],
      ),
    );
  }
}
