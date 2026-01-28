import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:genericos_app/core/constants/colors.dart';
import 'package:genericos_app/features/reserve/domain/entities/reserva.dart';
import 'package:genericos_app/features/reserve/providers/reserve_provider.dart';

/// Pantalla de Confirmación de Reserva
/// Muestra código, cuenta regresiva y acciones rápidas
class ReserveConfirmationScreen extends ConsumerStatefulWidget {
  const ReserveConfirmationScreen({super.key});

  @override
  ConsumerState<ReserveConfirmationScreen> createState() =>
      _ReserveConfirmationScreenState();
}

class _ReserveConfirmationScreenState
    extends ConsumerState<ReserveConfirmationScreen> {
  Timer? _timer;
  Duration _tiempoRestante = Duration.zero;

  @override
  void initState() {
    super.initState();
    _iniciarContadorRegresivo();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _iniciarContadorRegresivo() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final reserva = ref.read(reserveProvider).reserva;
      if (reserva != null && mounted) {
        setState(() {
          _tiempoRestante = reserva.tiempoRestante;
        });

        // Si expiró, cancelar timer
        if (_tiempoRestante == Duration.zero) {
          timer.cancel();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final reserveState = ref.watch(reserveProvider);
    final reserva = reserveState.reserva;

    if (reserva == null) {
      // Si no hay reserva, volver al inicio
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Icono de éxito
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 48,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 24),

              // Título
              Text(
                'Reserva confirmada',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Presenta este código en la farmacia',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Código de reserva grande
              _CodigoReservaCard(codigo: reserva.codigoReserva),
              const SizedBox(height: 24),

              // Info de la reserva
              _ReservaInfoCard(reserva: reserva),
              const SizedBox(height: 24),

              // Contador regresivo
              if (reserva.status.esActiva)
                _ContadorRegresivo(
                  tiempoRestante: _tiempoRestante,
                  horaRetiro: reserva.horaRetiro,
                ),
              const SizedBox(height: 24),

              // Acciones rápidas
              _AccionesRapidas(
                reserva: reserva,
                onIrAFarmacia: () => _abrirMaps(reserva),
                onLlamar: () => _llamarFarmacia(reserva),
                onCompartir: () => _compartirReserva(reserva),
              ),
              const SizedBox(height: 32),

              // Botón: Marcar "En camino"
              if (reserva.status == ReservaStatus.confirmada)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(reserveProvider.notifier).marcarEnCamino();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Estado actualizado: En camino'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.directions_walk),
                    label: const Text('Voy en camino'),
                  ),
                ),

              // Botón: Ya recogí
              if (reserva.status == ReservaStatus.enCamino)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(reserveProvider.notifier).marcarCompletada();
                      // Navegar a validación
                      context.go('/validate', extra: reserva);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Ya recogí mi medicamento'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Botón volver al inicio
              TextButton(
                onPressed: () {
                  ref.read(reserveProvider.notifier).reset();
                  context.go('/');
                },
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abrirMaps(Reserva reserva) async {
    final farmacia = reserva.stockInfo.farmacia;
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${farmacia.latitud},${farmacia.longitud}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _llamarFarmacia(Reserva reserva) async {
    final telefono = reserva.stockInfo.farmacia.telefono;
    if (telefono != null) {
      final url = Uri.parse('tel:$telefono');
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Teléfono no disponible')),
        );
      }
    }
  }

  void _compartirReserva(Reserva reserva) {
    final texto = '''
Mi reserva en ${reserva.stockInfo.farmacia.nombre}:
Código: ${reserva.codigoReserva}
Medicamento: ${reserva.stockInfo.medicamento.dci}
Hora de retiro: ${reserva.horaRetiroFormateada}
''';
    Clipboard.setData(ClipboardData(text: texto));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Datos de reserva copiados al portapapeles'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}

/// Card con el código de reserva grande
class _CodigoReservaCard extends StatelessWidget {
  final String codigo;

  const _CodigoReservaCard({required this.codigo});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: codigo));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Código copiado'),
            duration: Duration(seconds: 1),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Column(
          children: [
            Text(
              'CÓDIGO DE RESERVA',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    letterSpacing: 2,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              codigo,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.copy,
                    size: 14, color: AppColors.primary.withValues(alpha: 0.7)),
                const SizedBox(width: 4),
                Text(
                  'Toca para copiar',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primary.withValues(alpha: 0.7),
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Card con información de la reserva
class _ReservaInfoCard extends StatelessWidget {
  final Reserva reserva;

  const _ReservaInfoCard({required this.reserva});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.medication,
              label: 'Medicamento',
              value: reserva.stockInfo.medicamento.dci,
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.store,
              label: 'Farmacia',
              value: reserva.stockInfo.farmacia.nombre,
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.location_on,
              label: 'Dirección',
              value: reserva.stockInfo.farmacia.direccion,
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.schedule,
              label: 'Hora de retiro',
              value: reserva.horaRetiroFormateada,
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.shopping_cart,
              label: 'Cantidad',
              value:
                  '${reserva.cantidad} ${reserva.cantidad == 1 ? 'unidad' : 'unidades'}',
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.attach_money,
              label: 'Total',
              value: 'S/ ${reserva.precioTotal.toStringAsFixed(2)}',
              valueColor: AppColors.success,
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila de información
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: valueColor,
                ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

/// Contador regresivo hasta la hora de retiro
class _ContadorRegresivo extends StatelessWidget {
  final Duration tiempoRestante;
  final DateTime horaRetiro;

  const _ContadorRegresivo({
    required this.tiempoRestante,
    required this.horaRetiro,
  });

  @override
  Widget build(BuildContext context) {
    final horas = tiempoRestante.inHours;
    final minutos = tiempoRestante.inMinutes.remainder(60);
    final segundos = tiempoRestante.inSeconds.remainder(60);

    final esUrgente = tiempoRestante.inMinutes < 30;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: esUrgente ? AppColors.warningLight : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: esUrgente ? AppColors.warning : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                esUrgente ? Icons.timer : Icons.schedule,
                color: esUrgente ? AppColors.warning : AppColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                esUrgente
                    ? 'Tu hora de retiro se acerca'
                    : 'Tiempo hasta retiro',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: esUrgente
                          ? AppColors.warning
                          : AppColors.textSecondary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TiempoDigito(valor: horas, etiqueta: 'hrs'),
              const SizedBox(width: 8),
              Text(':', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(width: 8),
              _TiempoDigito(valor: minutos, etiqueta: 'min'),
              const SizedBox(width: 8),
              Text(':', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(width: 8),
              _TiempoDigito(valor: segundos, etiqueta: 'seg'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dígito del contador con etiqueta
class _TiempoDigito extends StatelessWidget {
  final int valor;
  final String etiqueta;

  const _TiempoDigito({required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            valor.toString().padLeft(2, '0'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          etiqueta,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

/// Acciones rápidas (GPS, Llamar, Compartir)
class _AccionesRapidas extends StatelessWidget {
  final Reserva reserva;
  final VoidCallback onIrAFarmacia;
  final VoidCallback onLlamar;
  final VoidCallback onCompartir;

  const _AccionesRapidas({
    required this.reserva,
    required this.onIrAFarmacia,
    required this.onLlamar,
    required this.onCompartir,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AccionButton(
            icon: Icons.navigation,
            label: 'Cómo llegar',
            onTap: onIrAFarmacia,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _AccionButton(
            icon: Icons.phone,
            label: 'Llamar',
            onTap: onLlamar,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _AccionButton(
            icon: Icons.share,
            label: 'Compartir',
            onTap: onCompartir,
          ),
        ),
      ],
    );
  }
}

/// Botón de acción individual
class _AccionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AccionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
