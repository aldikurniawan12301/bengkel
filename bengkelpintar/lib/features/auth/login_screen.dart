import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/role/role_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../services/service_interfaces.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_username.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Kolom ini wajib diisi.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final user = await context.read<AuthService>().login(
      _username.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    if (user == null) {
      setState(() {
        _loading = false;
        _error = 'Nama pengguna atau kata sandi salah.';
      });
      return;
    }
    final role = user.peran == 'admin' ? UserRole.admin : UserRole.mechanic;
    context.read<RoleProvider>().setRole(role);
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.paddingOf(context);
    return AppScaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageMargin + media.left,
          media.top + AppSpacing.xl,
          AppSpacing.pageMargin + media.right,
          MediaQuery.viewInsetsOf(context).bottom +
              media.bottom +
              AppSpacing.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.xl,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLg,
                          ),
                        ),
                        child: const AppLogo(size: 72),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Masuk ke BengkelPintar',
                        textAlign: TextAlign.center,
                        style: AppText.title.copyWith(color: AppColors.surface),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Kasir, katalog sparepart, dan diagnosis motor',
                        textAlign: TextAlign.center,
                        style: AppText.bodySmall.copyWith(
                          color: AppColors.navyMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _LoginCard(
                  username: _username,
                  password: _password,
                  obscure: _obscure,
                  loading: _loading,
                  error: _error,
                  onTogglePassword: () => setState(() => _obscure = !_obscure),
                  onLogin: _loading ? null : _login,
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Khusus akun admin dan mekanik bengkel',
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Center(
                  child: TextButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.serverSettings),
                    icon: const Icon(
                      AppIcons.dns,
                      size: AppSpacing.iconSmall,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      'Atur alamat server',
                      style: AppText.label.copyWith(color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.username,
    required this.password,
    required this.obscure,
    required this.loading,
    required this.error,
    required this.onTogglePassword,
    required this.onLogin,
  });

  final TextEditingController username;
  final TextEditingController password;
  final bool obscure;
  final bool loading;
  final String? error;
  final VoidCallback onTogglePassword;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      border: Border.all(color: AppColors.border),
      boxShadow: AppColors.cardShadow,
    ),
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Nama pengguna', style: AppText.label),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: username,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            prefixIcon: Icon(
              AppIcons.person,
              size: AppSpacing.iconSmall,
              color: AppColors.textMuted,
            ),
            hintText: 'Masukkan nama pengguna',
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Kata sandi', style: AppText.label),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: password,
          obscureText: obscure,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onLogin?.call(),
          decoration: InputDecoration(
            prefixIcon: const Icon(
              AppIcons.lock,
              size: AppSpacing.iconSmall,
              color: AppColors.textMuted,
            ),
            suffixIcon: IconButton(
              onPressed: onTogglePassword,
              tooltip: obscure
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              icon: Icon(
                obscure ? AppIcons.visibility : AppIcons.visibilityOff,
                size: AppSpacing.iconSmall,
                color: AppColors.textMuted,
              ),
            ),
            hintText: 'Masukkan kata sandi',
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.dangerSoft,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(
                color: AppColors.danger.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                const Icon(AppIcons.error, size: 16, color: AppColors.danger),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    error!,
                    style: AppText.bodySmall.copyWith(color: AppColors.danger),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton.primary(
          label: 'Masuk',
          icon: AppIcons.arrowForward,
          loading: loading,
          onPressed: onLogin,
        ),
      ],
    ),
  );
}
