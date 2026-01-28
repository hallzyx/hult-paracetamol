import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/scan/presentation/screens/scan_screen.dart';
import 'features/scan/presentation/screens/scan_result_screen.dart';
import 'features/scan/domain/entities/medicamento.dart';
import 'features/insurance/presentation/screens/coverage_screen.dart';
import 'features/insurance/domain/entities/cobertura_result.dart';
import 'features/pharmacy/presentation/screens/pharmacy_list_screen.dart';
import 'features/pharmacy/domain/entities/stock_info.dart';
import 'features/pharmacy/domain/entities/farmacia.dart';
import 'features/reserve/presentation/screens/reserve_screen.dart';
import 'features/reserve/presentation/screens/reserve_confirmation_screen.dart';
import 'features/reserve/presentation/screens/validation_screen.dart';
import 'features/reserve/domain/entities/reserva.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar estilo de barra de estado
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: GenericosApp(),
    ),
  );
}

/// Router de la aplicación con go_router
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    // Home
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),

    // User Flow 1: Escaneo de receta
    GoRoute(
      path: '/scan',
      name: 'scan',
      builder: (context, state) => const ScanScreen(),
    ),
    GoRoute(
      path: '/scan-result',
      name: 'scan-result',
      builder: (context, state) {
        final medicamento = state.extra as Medicamento?;
        if (medicamento == null) {
          // Medicamento de ejemplo para desarrollo
          return ScanResultScreen(
            medicamento: _demoMedicamento,
          );
        }
        return ScanResultScreen(medicamento: medicamento);
      },
    ),

    // User Flow 2: Cobertura y Farmacias
    GoRoute(
      path: '/coverage',
      name: 'coverage',
      builder: (context, state) {
        final medicamento = state.extra as Medicamento?;
        if (medicamento == null) {
          // Usar medicamento de demo para desarrollo
          return CoverageScreen(medicamento: _demoMedicamento);
        }
        return CoverageScreen(medicamento: medicamento);
      },
    ),
    GoRoute(
      path: '/pharmacies',
      name: 'pharmacies',
      builder: (context, state) {
        final coberturaResult = state.extra as CoberturaResult?;
        if (coberturaResult == null) {
          // Crear resultado de demo
          return PharmacyListScreen(
            coberturaResult: CoberturaResult.sinSeguro(_demoMedicamento),
          );
        }
        return PharmacyListScreen(coberturaResult: coberturaResult);
      },
    ),

    // User Flow 3: Reserva y Validación
    GoRoute(
      path: '/reserve',
      name: 'reserve',
      builder: (context, state) {
        final stockInfo = state.extra as StockInfo?;
        if (stockInfo == null) {
          // StockInfo de demo para desarrollo
          return ReserveScreen(stockInfo: _demoStockInfo);
        }
        return ReserveScreen(stockInfo: stockInfo);
      },
    ),
    GoRoute(
      path: '/reserve-confirmation',
      name: 'reserve-confirmation',
      builder: (context, state) => const ReserveConfirmationScreen(),
    ),
    GoRoute(
      path: '/validate',
      name: 'validate',
      builder: (context, state) {
        final reserva = state.extra as Reserva?;
        return ValidationScreen(reserva: reserva);
      },
    ),
  ],
);

/// Medicamento de ejemplo para desarrollo/demo
final _demoMedicamento = const Medicamento(
  id: 'demo-001',
  dci: 'Losartán',
  nombreComercial: 'Cozaar',
  concentracion: '50mg',
  formaFarmaceutica: 'Tableta',
  precioMarca: 95.00,
  precioGenerico: 12.50,
  bioequivalencia: BioequivalenciaStatus.certificado,
  certificacionDigemid: 'BE-2024-001',
  laboratorio: 'Lab Peruano SAC',
  enListado434: true,
);

/// Farmacia de ejemplo para desarrollo/demo
final _demoFarmacia = const Farmacia(
  id: 'farm-001',
  nombre: 'InkaFarma San Isidro',
  direccion: 'Av. Javier Prado Este 1234',
  distrito: 'San Isidro',
  latitud: -12.0897,
  longitud: -77.0375,
  telefono: '+51 1 234 5678',
  rating: 4.5,
  totalReviews: 128,
  tieneDelivery: true,
  aceptaReservas: true,
  horarioApertura: '08:00',
  horarioCierre: '22:00',
  cadena: CadenaFarmacia.inkafarma,
  confiabilidadStock: 0.95,
);

/// StockInfo de ejemplo para desarrollo/demo
final _demoStockInfo = StockInfo(
  farmacia: _demoFarmacia,
  medicamento: _demoMedicamento,
  tieneStock: true,
  cantidadDisponible: 15,
  precio: _demoMedicamento.precioGenerico,
  ultimaVerificacion: DateTime.now().subtract(const Duration(hours: 2)),
  distanciaKm: 1.2,
  confiabilidad: StockConfiabilidad.alta,
);

/// App principal de Genéricos Perú
class GenericosApp extends ConsumerWidget {
  const GenericosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Genéricos Perú',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light, // Forzar light mode por ahora
      routerConfig: _router,
    );
  }
}
