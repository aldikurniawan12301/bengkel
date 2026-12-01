import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/server_config.dart';
import 'core/navigation/app_router.dart';
import 'core/navigation/app_routes.dart';
import 'core/pos/draft_cart_controller.dart';
import 'core/role/role_provider.dart';
import 'core/theme/app_system_ui.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_scaffold.dart';
import 'features/auth/splash_screen.dart';
import 'services/api_client.dart';
import 'services/api_services.dart';
import 'services/service_interfaces.dart';

/// Navigator key global untuk menangani navigasi dari callback ApiClient.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Mode API: aplikasi terhubung ke server FastAPI.
///
/// File ini adalah entry point alternatif untuk build yang menggunakan
/// server sungguhan (produksi atau demo dengan server di laptop).
/// Untuk mode mock, gunakan main.dart.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('[BP] 1 sebelum configure');
  try {
    await AppSystemUi.configure().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('[BP] configure gagal/timeout: $e');
  }
  debugPrint('[BP] 2 sebelum runApp');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final Future<ServerConfig> _serverConfig = () async {
    debugPrint('[BP] 3 ServerConfig.load mulai');
    final c = await ServerConfig.load();
    debugPrint('[BP] 4 ServerConfig.load selesai');
    return c;
  }();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoleProvider(),
      child: FutureBuilder<ServerConfig>(
        future: _serverConfig,
        builder: (context, configSnapshot) {
          final roleProvider = context.read<RoleProvider>();
          final config = configSnapshot.data;
          if (config == null) {
            return _app(roleProvider, const SplashScreen(checkSession: false));
          }
          return _app(roleProvider, const SplashScreen(), config: config);
        },
      ),
    );
  }

  MaterialApp _app(
    RoleProvider roleProvider,
    Widget home, {
    ServerConfig? config,
  }) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'BengkelPintar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: home,
      builder: (context, child) {
        final viewport = AppViewport(child: child!);
        if (config == null) return viewport;

        return _ApiServicesScope(
          config: config,
          onUnauthorized: _navigateToLogin,
          onForbidden: _navigateToAccessDenied,
          onNetworkError: _navigateToServerUnreachable,
          child: viewport,
        );
      },
      onGenerateRoute: (settings) =>
          AppRouter.onGenerateRoute(settings, roleProvider.role),
    );
  }

  /// Navigasi ke layar login saat token kedaluwarsa.
  void _navigateToLogin() {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    });
  }

  /// Navigasi ke layar akses ditolak.
  void _navigateToAccessDenied() {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushNamed(AppRoutes.accessDenied);
    });
  }

  /// Navigasi ke layar server tidak terjangkau.
  void _navigateToServerUnreachable() {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushNamed(AppRoutes.serverUnreachable);
    });
  }
}

class _ApiServicesScope extends StatefulWidget {
  const _ApiServicesScope({
    required this.config,
    required this.onUnauthorized,
    required this.onForbidden,
    required this.onNetworkError,
    required this.child,
  });

  final ServerConfig config;
  final VoidCallback onUnauthorized;
  final VoidCallback onForbidden;
  final VoidCallback onNetworkError;
  final Widget child;

  @override
  State<_ApiServicesScope> createState() => _ApiServicesScopeState();
}

class _ApiServicesScopeState extends State<_ApiServicesScope> {
  late final ApiClient _client =
      ApiClient(baseUrlProvider: () => widget.config.effectiveUrl)
        ..onUnauthorized = widget.onUnauthorized
        ..onForbidden = widget.onForbidden
        ..onNetworkError = widget.onNetworkError;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<ServerConfig>.value(value: widget.config),
      ChangeNotifierProvider(create: (_) => DraftCartController()),
      Provider<ApiClient>.value(value: _client),
      Provider<AuthService>(create: (_) => ApiAuthService(_client)),
      Provider<ServerService>(create: (_) => ApiServerService(_client)),
      Provider<DiagnosisService>(create: (_) => ApiDiagnosisService(_client)),
      Provider<ProdukService>(create: (_) => ApiProdukService(_client)),
      Provider<JasaService>(create: (_) => ApiJasaService(_client)),
      Provider<TransaksiService>(create: (_) => ApiTransaksiService(_client)),
      Provider<LaporanService>(create: (_) => ApiLaporanService(_client)),
      Provider<PenggunaService>(create: (_) => ApiPenggunaService(_client)),
      Provider<KerusakanService>(create: (_) => ApiKerusakanService(_client)),
      Provider<KategoriService>(create: (_) => ApiKategoriService(_client)),
      Provider<PengaturanBengkelService>(
        create: (_) => ApiPengaturanBengkelService(_client),
      ),
    ],
    child: widget.child,
  );
}
