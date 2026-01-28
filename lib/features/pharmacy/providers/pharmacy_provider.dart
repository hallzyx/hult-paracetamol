import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/farmacia.dart';
import '../domain/entities/stock_info.dart';
import '../../scan/domain/entities/medicamento.dart';

/// Provider para búsqueda de farmacias con stock
final pharmacySearchProvider =
    StateNotifierProvider<PharmacySearchNotifier, PharmacySearchState>((ref) {
  return PharmacySearchNotifier();
});

/// Notifier para manejar búsqueda de farmacias
class PharmacySearchNotifier extends StateNotifier<PharmacySearchState> {
  PharmacySearchNotifier() : super(const PharmacySearchState());

  /// Busca farmacias cercanas con stock del medicamento
  Future<void> buscarFarmacias(Medicamento medicamento) async {
    state = state.copyWith(
      status: PharmacySearchStatus.buscando,
      radioKm: 5.0,
    );

    try {
      // Simular búsqueda inicial en 5km
      await Future.delayed(const Duration(milliseconds: 1200));

      var farmacias = await _buscarEnRadio(medicamento, 5.0);

      if (farmacias.isEmpty) {
        // Expandir búsqueda a 10km
        state = state.copyWith(
          status: PharmacySearchStatus.expandiendo,
          radioKm: 10.0,
        );

        await Future.delayed(const Duration(milliseconds: 800));
        farmacias = await _buscarEnRadio(medicamento, 10.0);
      }

      if (farmacias.isEmpty) {
        state = state.copyWith(
          status: PharmacySearchStatus.sinResultados,
          farmacias: [],
        );
      } else {
        state = state.copyWith(
          status: PharmacySearchStatus.encontrado,
          farmacias: farmacias,
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: PharmacySearchStatus.error,
        errorMessage: 'Error al buscar farmacias: $e',
      );
    }
  }

  /// Simula búsqueda de farmacias en un radio
  Future<List<StockInfo>> _buscarEnRadio(
    Medicamento medicamento,
    double radioKm,
  ) async {
    // Datos de ejemplo para demo
    // En producción: llamar API de farmacias
    final farmaciasDemo = [
      const Farmacia(
        id: '1',
        nombre: 'InkaFarma',
        direccion: 'Av. Javier Prado 1234',
        distrito: 'San Isidro',
        latitud: -12.0897,
        longitud: -77.0282,
        telefono: '01-6198000',
        rating: 4.8,
        totalReviews: 1250,
        tieneDelivery: true,
        aceptaReservas: true,
        cadena: CadenaFarmacia.inkafarma,
        confiabilidadStock: 0.95,
      ),
      const Farmacia(
        id: '2',
        nombre: 'MiFarma',
        direccion: 'Jr. de la Union 567',
        distrito: 'Lima Cercado',
        latitud: -12.0464,
        longitud: -77.0428,
        telefono: '01-3113111',
        rating: 4.5,
        totalReviews: 890,
        tieneDelivery: true,
        aceptaReservas: true,
        cadena: CadenaFarmacia.mifarma,
        confiabilidadStock: 0.92,
      ),
      const Farmacia(
        id: '3',
        nombre: 'Boticas Arcángel',
        direccion: 'Av. Larco 890',
        distrito: 'Miraflores',
        latitud: -12.1191,
        longitud: -77.0306,
        telefono: '01-4451234',
        rating: 4.6,
        totalReviews: 650,
        tieneDelivery: false,
        aceptaReservas: true,
        cadena: CadenaFarmacia.arcangel,
        confiabilidadStock: 0.88,
      ),
      const Farmacia(
        id: '4',
        nombre: 'Farmacia Salud Total',
        direccion: 'Av. Brasil 456',
        distrito: 'Jesús María',
        latitud: -12.0726,
        longitud: -77.0507,
        telefono: '01-2615678',
        rating: 4.2,
        totalReviews: 320,
        tieneDelivery: false,
        aceptaReservas: false,
        cadena: CadenaFarmacia.independiente,
        confiabilidadStock: 0.75,
      ),
      const Farmacia(
        id: '5',
        nombre: 'Boticas & Salud',
        direccion: 'Av. Arequipa 2345',
        distrito: 'Lince',
        latitud: -12.0838,
        longitud: -77.0355,
        telefono: '01-4707890',
        rating: 4.3,
        totalReviews: 480,
        tieneDelivery: true,
        aceptaReservas: true,
        cadena: CadenaFarmacia.boticasSalud,
        confiabilidadStock: 0.90,
      ),
    ];

    // Simular distancias y precios variables
    final ahora = DateTime.now();
    return farmaciasDemo
        .map((farmacia) {
          // Distancia simulada basada en el orden
          final distancia = (farmaciasDemo.indexOf(farmacia) + 1) * 0.8 +
              (farmacia.id.hashCode % 10) / 10;

          // Precio con variación pequeña
          final variacionPrecio = (farmacia.id.hashCode % 20 - 10) / 100;
          final precio = medicamento.precioGenerico * (1 + variacionPrecio);

          // Confiabilidad basada en la farmacia
          final confiabilidad = farmacia.confiabilidadStock >= 0.90
              ? StockConfiabilidad.alta
              : farmacia.confiabilidadStock >= 0.75
                  ? StockConfiabilidad.media
                  : StockConfiabilidad.baja;

          return StockInfo(
            farmacia: farmacia,
            medicamento: medicamento,
            tieneStock: true,
            cantidadDisponible: 10 + (farmacia.id.hashCode % 50),
            precio: precio,
            ultimaVerificacion: ahora.subtract(
              Duration(hours: farmacia.id.hashCode % 5),
            ),
            distanciaKm: distancia <= radioKm ? distancia : radioKm + 1,
            confiabilidad: confiabilidad,
          );
        })
        .where((stock) => stock.distanciaKm <= radioKm)
        .toList();
  }

  /// Cambia el filtro activo
  void cambiarFiltro(PharmacyFilter filtro) {
    state = state.copyWith(filtroActivo: filtro);
  }

  /// Resetea la búsqueda
  void reset() {
    state = const PharmacySearchState();
  }
}

/// Provider para la farmacia seleccionada
final farmaciaSeleccionadaProvider = StateProvider<StockInfo?>((ref) => null);

/// Provider para contar farmacias con stock
final farmaciaCountProvider = Provider<int>((ref) {
  final searchState = ref.watch(pharmacySearchProvider);
  return searchState.farmacias.length;
});

/// Provider para mejor precio encontrado
final mejorPrecioProvider = Provider<StockInfo?>((ref) {
  final searchState = ref.watch(pharmacySearchProvider);
  if (searchState.farmacias.isEmpty) return null;

  return searchState.farmacias.reduce(
    (a, b) => a.precio < b.precio ? a : b,
  );
});

/// Provider para farmacia más cercana
final farmaciaMasCercanaProvider = Provider<StockInfo?>((ref) {
  final searchState = ref.watch(pharmacySearchProvider);
  if (searchState.farmacias.isEmpty) return null;

  return searchState.farmacias.reduce(
    (a, b) => a.distanciaKm < b.distanciaKm ? a : b,
  );
});
