import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/list_card.dart';
import '../../data/models/user.dart';
import '../../services/service_interfaces.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.user});
  final User user;
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_password.text.length < 6) {
      _msg('Kata sandi minimal 6 karakter.');
      return;
    }
    setState(() => _loading = true);
    final ok = await context.read<PenggunaService>().resetPassword(
      widget.user.id,
      _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    _msg(ok ? 'Kata sandi berhasil diubah.' : 'Reset password gagal.');
    if (ok) Navigator.pop(context);
  }

  void _msg(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) => AppScaffold(
    backgroundColor: AppColors.background,
    body: Column(
      children: [
        BlueHeader(
          title: 'Reset Password',
          type: BlueHeaderType.h2,
          onBack: () => Navigator.maybePop(context),
        ),
        Expanded(
          child: ListView(
            padding: AppInsets.page(
              context,
              top: AppSpacing.contentTopGap,
              bottom: AppSpacing.xl,
            ),
            children: [
              ListCard(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(
                    AppIcons.person,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: widget.user.nama,
                subtitle:
                    '${widget.user.username ?? '-'} · ${widget.user.peran}',
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                padding: AppSpacing.cardInsets,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: 'Password Baru',
                        helperText: 'Minimal 6 karakter',
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? AppIcons.visibility
                                : AppIcons.visibilityOff,
                            size: AppSpacing.iconSmall,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton.primary(
                      label: 'Simpan',
                      loading: _loading,
                      onPressed: _loading ? null : _save,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
