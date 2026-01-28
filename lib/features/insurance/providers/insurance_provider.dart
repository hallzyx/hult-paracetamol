import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/seguro.dart';
import '../domain/entities/cobertura_result.dart';
import '../../scan/domain/entities/medicamento.dart';

/// Provider para el seguro del usuario actual
final seguroUsuarioProvider = StateProvider<Seguro?>((ref) => null);

/// Provider para verificación de cobertura
final coberturaProvider =
    StateNotifierProvider<CoberturaNotifier, CoberturaState>((ref) {
  return CoberturaNotifier(ref);
});

/// Notifier para manejar verificación de cobertura
class CoberturaNotifier extends StateNotifier<CoberturaState> {
  final Ref _ref;

  CoberturaNotifier(this._ref) : super(const CoberturaState());

  /// Verifica cobertura de un medicamento
  Future<void> verificarCobertura(Medicamento medicamento) async {
    state = state.copyWith(status: CoberturaStatus.verificando);

    try {
      // Simular delay de red
      await Future.delayed(const Duration(milliseconds: 1500));

      final seguro = _ref.read(seguroUsuarioProvider);

      if (seguro == null || seguro.tipo == TipoSeguro.ninguno) {
        // Usuario sin seguro
        state = state.copyWith(
          status: CoberturaStatus.verificado,
          resultado: CoberturaResult.sinSeguro(medicamento),
        );
        return;
      }

      // Simular verificación de cobertura
      // En producción: llamar API del seguro
      final estaCubierto = await _verificarEnPetitorio(medicamento, seguro);

      if (estaCubierto) {
        state = state.copyWith(
          status: CoberturaStatus.verificado,
          resultado: CoberturaResult.cubierto(
            medicamento: medicamento,
            seguro: seguro,
          ),
        );
      } else {
        // Buscar alternativas cubiertas
        final alternativas = await _buscarAlternativasCubiertas(
          medicamento,
          seguro,
        );

        state = state.copyWith(
          status: CoberturaStatus.verificado,
          resultado: CoberturaResult.noCubierto(
            medicamento: medicamento,
            seguro: seguro,
            alternativas: alternativas,
          ),
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: CoberturaStatus.error,
        errorMessage: 'Error al verificar cobertura: $e',
      );
    }
  }

  /// Verifica si el medicamento está en el petitorio del seguro
  Future<bool> _verificarEnPetitorio(
    Medicamento medicamento,
    Seguro seguro,
  ) async {
    // Simulación: Los medicamentos del listado 434 están cubiertos
    // con 80% de probabilidad
    await Future.delayed(const Duration(milliseconds: 500));

    if (medicamento.enListado434) {
      return true; // Medicamentos esenciales siempre cubiertos
    }

    // Simulación aleatoria para demo
    return medicamento.dci.hashCode % 3 != 0;
  }

  /// Busca alternativas cubiertas del mismo componente
  Future<List<MedicamentoAlternativo>> _buscarAlternativasCubiertas(
    Medicamento medicamento,
    Seguro seguro,
  ) async {
    // En producción: buscar en BD alternativas con mismo DCI
    await Future.delayed(const Duration(milliseconds: 300));

    // Datos de ejemplo
    return [
      MedicamentoAlternativo(
        medicamento: Medicamento(
          id: 'alt1',
          dci: medicamento.dci,
          nombreComercial: '${medicamento.dci} - Lab Peruano',
          concentracion: medicamento.concentracion,
          formaFarmaceutica: medicamento.formaFarmaceutica,
          precioMarca: medicamento.precioMarca,
          precioGenerico: medicamento.precioGenerico * 1.2,
          bioequivalencia: BioequivalenciaStatus.certificado,
          enListado434: true,
        ),
        copago: seguro.calcularCopago(medicamento.precioGenerico * 1.2),
      ),
      MedicamentoAlternativo(
        medicamento: Medicamento(
          id: 'alt2',
          dci: medicamento.dci,
          nombreComercial: '${medicamento.dci} - Lab Nacional',
          concentracion: medicamento.concentracion,
          formaFarmaceutica: medicamento.formaFarmaceutica,
          precioMarca: medicamento.precioMarca,
          precioGenerico: medicamento.precioGenerico * 1.4,
          bioequivalencia: BioequivalenciaStatus.sinCertificacion,
          enListado434: true,
        ),
        copago: seguro.calcularCopago(medicamento.precioGenerico * 1.4),
      ),
    ];
  }

  /// Selecciona una alternativa cubierta
  void seleccionarAlternativa(MedicamentoAlternativo alternativa) {
    final seguro = _ref.read(seguroUsuarioProvider);
    if (seguro == null) return;

    state = state.copyWith(
      status: CoberturaStatus.verificado,
      resultado: CoberturaResult.cubierto(
        medicamento: alternativa.medicamento,
        seguro: seguro,
      ),
    );
  }

  /// Continuar sin cobertura (pagar 100%)
  void continuarSinCobertura(Medicamento medicamento) {
    state = state.copyWith(
      status: CoberturaStatus.verificado,
      resultado: CoberturaResult.sinSeguro(medicamento),
    );
  }

  /// Resetea el estado
  void reset() {
    state = const CoberturaState();
  }
}

/// Provider para configurar el seguro del usuario
final configurarSeguroProvider = Provider((ref) {
  return (Seguro seguro) {
    ref.read(seguroUsuarioProvider.notifier).state = seguro;
  };
});

/// Provider para verificar si el usuario tiene seguro configurado
final tieneSeguroProvider = Provider<bool>((ref) {
  final seguro = ref.watch(seguroUsuarioProvider);
  return seguro != null && seguro.tipo != TipoSeguro.ninguno;
});
