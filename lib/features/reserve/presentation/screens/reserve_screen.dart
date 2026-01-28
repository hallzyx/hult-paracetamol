import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:genericos_app/core/constants/colors.dart';
import 'package:genericos_app/features/reserve/domain/entities/reserva.dart';
import 'package:genericos_app/features/reserve/providers/reserve_provider.dart';
import 'package:genericos_app/features/pharmacy/domain/entities/stock_info.dart';

/// Pantalla de Reserva de Medicamento
/// Formulario con nombre, teléfono, selector de hora y cantidad
class ReserveScreen extends ConsumerStatefulWidget {
  final StockInfo stockInfo;

  const ReserveScreen({
    super.key,
    required this.stockInfo,
  });

  @override
  ConsumerState<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends ConsumerState<ReserveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  DateTime? _horaSeleccionada;
  int _cantidad = 1;

  @override
  void initState() {
    super.initState();
    // Iniciar flujo de reserva
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reserveProvider.notifier).iniciarReserva(widget.stockInfo);
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reserveState = ref.watch(reserveProvider);
    final horariosDisponibles = ref.watch(horariosDisponiblesProvider);

    // Escuchar cambios de estado para navegación
    ref.listen<ReserveState>(reserveProvider, (previous, next) {
      if (next.status == ReserveFlowStatus.confirmado && next.reserva != null) {
        context.go('/reserve-confirmation');
      } else if (next.status == ReserveFlowStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage ?? 'Error al procesar la reserva'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservar medicamento'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            ref.read(reserveProvider.notifier).reset();
            context.pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resumen del medicamento
              _MedicamentoResumenCard(stockInfo: widget.stockInfo),
              const SizedBox(height: 24),

              // Sección: Datos de contacto
              Text(
                'Datos de contacto',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),

              // Campo: Nombre
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                  hintText: 'Juan Pérez',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa tu nombre';
                  }
                  if (value.trim().length < 3) {
                    return 'Nombre muy corto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Campo: Teléfono
              TextFormField(
                controller: _telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  hintText: '987 654 321',
                  prefixIcon: Icon(Icons.phone_outlined),
                  prefixText: '+51 ',
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(9),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa tu teléfono';
                  }
                  if (value.length < 9) {
                    return 'Teléfono inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Sección: Cantidad
              Text(
                'Cantidad',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _CantidadSelector(
                cantidad: _cantidad,
                precioUnitario: widget.stockInfo.precio,
                onChanged: (value) => setState(() => _cantidad = value),
              ),
              const SizedBox(height: 24),

              // Sección: Hora de retiro
              Text(
                'Hora de retiro',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Selecciona cuándo pasarás a recoger',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              _HorarioSelector(
                horarios: horariosDisponibles,
                seleccionado: _horaSeleccionada,
                onSelected: (hora) => setState(() => _horaSeleccionada = hora),
              ),
              const SizedBox(height: 32),

              // Resumen de precio
              _PrecioResumen(
                cantidad: _cantidad,
                precioUnitario: widget.stockInfo.precio,
              ),
              const SizedBox(height: 16),

              // Botón confirmar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: reserveState.isLoading ? null : _confirmarReserva,
                  child: reserveState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Confirmar reserva'),
                ),
              ),
              const SizedBox(height: 16),

              // Nota sobre tiempo límite
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: AppColors.warningDark, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'La reserva se mantendrá por 2 horas después de la hora de retiro seleccionada.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.warningDark,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmarReserva() {
    if (!_formKey.currentState!.validate()) return;

    if (_horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una hora de retiro'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    ref.read(reserveProvider.notifier).crearReserva(
          nombreContacto: _nombreController.text.trim(),
          telefonoContacto: '+51${_telefonoController.text}',
          horaRetiro: _horaSeleccionada!,
          cantidad: _cantidad,
        );
  }
}

/// Card con resumen del medicamento a reservar
class _MedicamentoResumenCard extends StatelessWidget {
  final StockInfo stockInfo;

  const _MedicamentoResumenCard({required this.stockInfo});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.medication, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stockInfo.medicamento.dci,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${stockInfo.medicamento.concentracion} - ${stockInfo.medicamento.formaFarmaceutica}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.store,
                          size: 14, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        stockInfo.farmacia.nombre,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Selector de cantidad con botones +/-
class _CantidadSelector extends StatelessWidget {
  final int cantidad;
  final double precioUnitario;
  final ValueChanged<int> onChanged;

  const _CantidadSelector({
    required this.cantidad,
    required this.precioUnitario,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Botón decrementar
          IconButton.filled(
            onPressed: cantidad > 1 ? () => onChanged(cantidad - 1) : null,
            icon: const Icon(Icons.remove),
            style: IconButton.styleFrom(
              backgroundColor:
                  cantidad > 1 ? AppColors.primary : AppColors.surfaceVariant,
              foregroundColor:
                  cantidad > 1 ? Colors.white : AppColors.textMuted,
            ),
          ),
          // Cantidad
          Expanded(
            child: Column(
              children: [
                Text(
                  '$cantidad',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  cantidad == 1 ? 'unidad' : 'unidades',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          // Botón incrementar
          IconButton.filled(
            onPressed: cantidad < 10 ? () => onChanged(cantidad + 1) : null,
            icon: const Icon(Icons.add),
            style: IconButton.styleFrom(
              backgroundColor:
                  cantidad < 10 ? AppColors.primary : AppColors.surfaceVariant,
              foregroundColor:
                  cantidad < 10 ? Colors.white : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Selector de horarios disponibles
class _HorarioSelector extends StatelessWidget {
  final List<DateTime> horarios;
  final DateTime? seleccionado;
  final ValueChanged<DateTime> onSelected;

  const _HorarioSelector({
    required this.horarios,
    required this.seleccionado,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (horarios.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule, color: AppColors.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No hay horarios disponibles para hoy. Intenta mañana.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.error,
                    ),
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: horarios.map((hora) {
        final isSelected = seleccionado == hora;
        final horaFormateada =
            '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}';

        return ChoiceChip(
          label: Text(horaFormateada),
          selected: isSelected,
          onSelected: (_) => onSelected(hora),
          selectedColor: AppColors.primaryLight,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        );
      }).toList(),
    );
  }
}

/// Resumen del precio total
class _PrecioResumen extends StatelessWidget {
  final int cantidad;
  final double precioUnitario;

  const _PrecioResumen({
    required this.cantidad,
    required this.precioUnitario,
  });

  @override
  Widget build(BuildContext context) {
    final total = cantidad * precioUnitario;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total a pagar',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '$cantidad x S/ ${precioUnitario.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          Text(
            'S/ ${total.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
