import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/server_config.dart';
import 'core/navigation/app_router.dart';
import 'core/pos/draft_cart_controller.dart';
import 'core/role/role_provider.dart';
import 'core/theme/app_system_ui.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_scaffold.dart';
import 'data/models/user.dart';
import 'features/auth/splash_screen.dart';
import 'services/mock_services.dart';
import 'services/mock_store.dart';
import 'services/mock_failure.dart';
import 'services/service_interfaces.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSystemUi.configure();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final Future<MockStore> _mockStore = MockStore.load();
  static final Future<ServerConfig> _serverConfig = ServerConfig.load();
  static final MockFailureController _mockFailure = MockFailureController();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoleProvider(),
      child: FutureBuilder<MockStore>(
        future: _mockStore,
        builder: (context, snapshot) {
          final roleProvider = context.read<RoleProvider>();
          final store = snapshot.data;
          if (store == null) {
            return _app(roleProvider, const SplashScreen(checkSession: false));
          }

          return FutureBuilder<ServerConfig>(
            future: _serverConfig,
            builder: (context, configSnapshot) {
              final config = configSnapshot.data;
              if (config == null) {
                return _app(
                  roleProvider,
                  const SplashScreen(checkSession: false),
                );
              }
              return _app(
                roleProvider,
                const SplashScreen(),
                store: store,
                config: config,
              );
            },
          );
        },
      ),
    );
  }

  MaterialApp _app(
    RoleProvider roleProvider,
    Widget home, {
    MockStore? store,
    ServerConfig? config,
  }) {
    return MaterialApp(
      title: 'BengkelPintar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: home,
      builder: (context, child) {
        final viewport = AppViewport(child: child!);
        if (store == null || config == null) return viewport;

        return _MockServicesScope(
          store: store,
          config: config,
          roleProvider: roleProvider,
          failure: _mockFailure,
          child: viewport,
        );
      },
      onGenerateRoute: (settings) =>
          AppRouter.onGenerateRoute(settings, roleProvider.role),
    );
  }
}

class _MockServicesScope extends StatefulWidget {
  const _MockServicesScope({
    required this.store,
    required this.config,
    required this.roleProvider,
    required this.failure,
    required this.child,
  });

  final MockStore store;
  final ServerConfig config;
  final RoleProvider roleProvider;
  final MockFailureController failure;
  final Widget child;

  @override
  State<_MockServicesScope> createState() => _MockServicesScopeState();
}

class _MockServicesScopeState extends State<_MockServicesScope> {
  User activeUser() => widget.store.users.firstWhere(
    (user) =>
        user.peran ==
        (widget.roleProvider.role == UserRole.admin ? 'admin' : 'mekanik'),
  );

  @override
  Widget build(BuildContext context) {
    MockFailureController.global = widget.failure;
    return MultiProvider(
      providers: [
        Provider<MockStore>.value(value: widget.store),
        ChangeNotifierProvider<ServerConfig>.value(value: widget.config),
        ChangeNotifierProvider<MockFailureController>.value(
          value: widget.failure,
        ),
        Provider<AuthService>(create: (_) => MockAuthService(widget.store)),
        Provider<ServerService>(create: (_) => MockServerService()),
        Provider<DiagnosisService>(
          create: (_) => MockDiagnosisService(widget.store, activeUser),
        ),
        Provider<ProdukService>(
          create: (_) => MockProdukService(widget.store, activeUser),
        ),
        Provider<JasaService>(
          create: (_) => MockJasaService(widget.store, activeUser),
        ),
        Provider<TransaksiService>(
          create: (_) => MockTransaksiService(widget.store, activeUser),
        ),
        Provider<LaporanService>(
          create: (_) => MockLaporanService(widget.store, activeUser),
        ),
        Provider<PenggunaService>(
          create: (_) => MockPenggunaService(widget.store, activeUser),
        ),
        Provider<KerusakanService>(
          create: (_) => MockKerusakanService(widget.store, activeUser),
        ),
        Provider<KategoriService>(
          create: (_) => MockKategoriService(widget.store, activeUser),
        ),
        Provider<PengaturanBengkelService>(
          create: (_) => MockPengaturanBengkelService(widget.store, activeUser),
        ),
        ChangeNotifierProvider(create: (_) => DraftCartController()),
      ],
      child: widget.child,
    );
  }
}
