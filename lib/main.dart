import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/colors.dart';
import 'core/theme/app_theme.dart';
import 'core/services/storage_service.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/search/presentation/screens/search_screen.dart';
import 'features/history/presentation/screens/history_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar SharedPreferences antes de runApp
  final prefs = await SharedPreferences.getInstance();

  // Configurar estilo de barra de estado
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        // Override del provider con la instancia de SharedPreferences
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const GenericosApp(),
    ),
  );
}

/// Keys para los navegadores de cada tab
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Router de la aplicación con go_router y ShellRoute para bottom nav
final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    // Shell con Bottom Navigation
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return MainScaffold(child: child);
      },
      routes: [
        // Tab: Home
        GoRoute(
          path: '/',
          name: 'home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
        // Tab: Search
        GoRoute(
          path: '/search',
          name: 'search',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SearchScreen(),
          ),
        ),
        // Tab: History
        GoRoute(
          path: '/history',
          name: 'history',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HistoryScreen(),
          ),
        ),
        // Tab: Profile
        GoRoute(
          path: '/profile',
          name: 'profile',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfileScreen(),
          ),
        ),
      ],
    ),

    // Rutas fuera del shell (pantallas completas sin bottom nav)
    // User Flow 1: Escaneo de receta
    GoRoute(
      path: '/scan',
      name: 'scan',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ScanScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation.drive(
              Tween(begin: const Offset(0, 1), end: Offset.zero).chain(
                CurveTween(curve: Curves.easeOutCubic),
              ),
            ),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/scan-result',
      name: 'scan-result',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final medicamento = state.extra as Medicamento?;
        final screen = medicamento == null
            ? ScanResultScreen(medicamento: _demoMedicamento)
            : ScanResultScreen(medicamento: medicamento);
        return CustomTransitionPage(
          key: state.pageKey,
          child: screen,
          transitionsBuilder: _slideFromRightTransition,
        );
      },
    ),

    // User Flow 2: Cobertura y Farmacias
    GoRoute(
      path: '/coverage',
      name: 'coverage',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final medicamento = state.extra as Medicamento?;
        final screen = medicamento == null
            ? CoverageScreen(medicamento: _demoMedicamento)
            : CoverageScreen(medicamento: medicamento);
        return CustomTransitionPage(
          key: state.pageKey,
          child: screen,
          transitionsBuilder: _slideFromRightTransition,
        );
      },
    ),
    GoRoute(
      path: '/pharmacies',
      name: 'pharmacies',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final coberturaResult = state.extra as CoberturaResult?;
        final screen = coberturaResult == null
            ? PharmacyListScreen(
                coberturaResult: CoberturaResult.sinSeguro(_demoMedicamento))
            : PharmacyListScreen(coberturaResult: coberturaResult);
        return CustomTransitionPage(
          key: state.pageKey,
          child: screen,
          transitionsBuilder: _slideFromRightTransition,
        );
      },
    ),

    // User Flow 3: Reserva y Validación
    GoRoute(
      path: '/reserve',
      name: 'reserve',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final stockInfo = state.extra as StockInfo?;
        final screen = stockInfo == null
            ? ReserveScreen(stockInfo: _demoStockInfo)
            : ReserveScreen(stockInfo: stockInfo);
        return CustomTransitionPage(
          key: state.pageKey,
          child: screen,
          transitionsBuilder: _slideFromRightTransition,
        );
      },
    ),
    GoRoute(
      path: '/reserve-confirmation',
      name: 'reserve-confirmation',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ReserveConfirmationScreen(),
        transitionsBuilder: _scaleUpTransition,
      ),
    ),
    GoRoute(
      path: '/validate',
      name: 'validate',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final reserva = state.extra as Reserva?;
        return CustomTransitionPage(
          key: state.pageKey,
          child: ValidationScreen(reserva: reserva),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: animation.drive(
                Tween(begin: const Offset(0, 1), end: Offset.zero).chain(
                  CurveTween(curve: Curves.easeOutCubic),
                ),
              ),
              child: child,
            );
          },
        );
      },
    ),
  ],
);

/// Transición slide desde la derecha
Widget _slideFromRightTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return SlideTransition(
    position: animation.drive(
      Tween(begin: const Offset(1, 0), end: Offset.zero).chain(
        CurveTween(curve: Curves.easeOutCubic),
      ),
    ),
    child: child,
  );
}

/// Transición scale up (zoom in)
Widget _scaleUpTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(
    opacity: animation,
    child: ScaleTransition(
      scale: animation.drive(
        Tween(begin: 0.9, end: 1.0).chain(
          CurveTween(curve: Curves.easeOut),
        ),
      ),
      child: child,
    ),
  );
}

/// Medicamento de ejemplo para desarrollo/demo
const _demoMedicamento = Medicamento(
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
const _demoFarmacia = Farmacia(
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
      themeMode: ThemeMode.light,
      routerConfig: _router,
    );
  }
}

/// Scaffold principal con Bottom Navigation Bar
class MainScaffold extends StatelessWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const _BottomNavBar(),
      floatingActionButton: _ScanFAB(
        onTap: () => context.push('/scan'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

/// Bottom Navigation Bar
class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Inicio',
                isActive: location == '/',
                onTap: () => context.go('/'),
              ),
              _NavItem(
                icon: Icons.search_outlined,
                activeIcon: Icons.search,
                label: 'Buscar',
                isActive: location == '/search',
                onTap: () => context.go('/search'),
              ),
              const SizedBox(width: 56), // Espacio para FAB
              _NavItem(
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long,
                label: 'Historial',
                isActive: location == '/history',
                onTap: () => context.go('/history'),
              ),
              _NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Perfil',
                isActive: location == '/profile',
                onTap: () => context.go('/profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Item del bottom nav
class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? AppColors.primary : AppColors.textMuted,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// FAB central de escaneo
class _ScanFAB extends StatelessWidget {
  final VoidCallback onTap;

  const _ScanFAB({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.qr_code_scanner,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
