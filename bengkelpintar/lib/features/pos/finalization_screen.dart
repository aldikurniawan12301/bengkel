import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/dashed_divider.dart';
import '../../core/widgets/floating_action_bar.dart';
import '../../data/models/pengaturan_bengkel.dart';
import '../../data/models/transaksi.dart';
import '../../services/service_interfaces.dart';
import 'receipt_screen.dart';

class FinalizationScreen extends StatefulWidget {
  const FinalizationScreen({super.key, required this.transaction});
  final Transaksi transaction;
  @override
  State<FinalizationScreen> createState() => _FinalizationScreenState();
}

class _FinalizationScreenState extends State<FinalizationScreen> {
  String _method = 'tunai';
  final _paid = TextEditingController();
  bool _loading = false;
  Transaksi? _finalized;
  late Future<PengaturanBengkel> _settings;

  @override
  void dispose() {
    _paid.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _settings = context.read<PengaturanBengkelService>().getSettings();
  }

  Future<void> _finalize() async {
    final paid = _paidAmount;
    if (paid < widget.transaction.total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah dibayar belum mencukupi.')),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalisasi transaksi?'),
        content: const Text(
          'Finalisasi transaksi? Stok akan berkurang dan draft tidak bisa diubah lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          AppButton.primary(
            label: 'Finalisasi',
            expand: false,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loading = true);
    try {
      final result = await context.read<TransaksiService>().finalizeTransaction(
        widget.transaction.id,
        metodeBayar: _method,
        jumlahDibayar: paid,
      );
      if (mounted) setState(() => _finalized = result);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Bad state: ', '')),
          ),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  int get _paidAmount =>
      int.tryParse(_paid.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
      widget.transaction.total;

  void _setQuickAmount(int amount) {
    setState(() {
      _paid.text = '$amount';
      _paid.selection = TextSelection.collapsed(offset: _paid.text.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = _finalized ?? widget.transaction;
    if (_finalized != null) {
      return FutureBuilder<PengaturanBengkel>(
        future: _settings,
        builder: (context, snapshot) =>
            ReceiptScreen(transaction: item, settings: snapshot.data),
      );
    }
    final diff = _paidAmount - item.total;
    final isShort = diff < 0;
    final quickAmounts = <int>{
      item.total,
      if (item.total <= 50000) 50000,
      if (item.total <= 100000) 100000,
      if (item.total <= 200000) 200000,
      if (item.total > 200000) ((item.total / 50000).ceil() * 50000),
    }.toList();

    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          BlueHeader(
            title: 'Pembayaran',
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
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.cardShadow,
                  ),
                  padding: AppSpacing.cardInsets,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.namaPelanggan.trim().isEmpty
                                  ? 'Pelanggan Umum'
                                  : item.namaPelanggan,
                              style: AppText.heading,
                            ),
                          ),
                          Text(
                            item.nomor,
                            style: AppText.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      if (item.platNomor.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(item.platNomor, style: AppText.bodySmall),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      const DashedDivider(),
                      const SizedBox(height: AppSpacing.sm),
                      for (final line in item.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${line.nama} (${line.jumlah}×)',
                                  style: AppText.body,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                formatRupiah(line.subtotal),
                                style: AppText.body.copyWith(
                                  color: AppColors.textTitle,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      const DashedDivider(),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total Tagihan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.heading,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                formatRupiah(item.total),
                                textAlign: TextAlign.end,
                                style: AppText.title.copyWith(
                                  color: AppColors.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
                      const Text('Metode Pembayaran', style: AppText.heading),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          ChoiceChip(
                            label: const Text('Tunai'),
                            selected: _method == 'tunai',
                            onSelected: (_) =>
                                setState(() => _method = 'tunai'),
                          ),
                          ChoiceChip(
                            label: const Text('Transfer'),
                            selected: _method == 'transfer',
                            onSelected: (_) => setState(() {
                              _method = 'transfer';
                              _paid.text = '${item.total}';
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _paid,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Jumlah Dibayar',
                          prefixText: 'Rp ',
                          hintText: '${item.total}',
                        ),
                      ),
                      if (_method == 'tunai') ...[
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final amount in quickAmounts)
                              ActionChip(
                                label: Text(
                                  amount == item.total
                                      ? 'Uang Pas'
                                      : formatRupiah(amount),
                                  style: AppText.bodySmall.copyWith(
                                    color: AppColors.textTitle,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                backgroundColor: AppColors.surfaceRaised,
                                side: const BorderSide(color: AppColors.border),
                                onPressed: () => _setQuickAmount(amount),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: isShort
                              ? AppColors.dangerSoft
                              : AppColors.successSoft,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          border: Border.all(
                            color:
                                (isShort ? AppColors.danger : AppColors.success)
                                    .withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isShort ? AppIcons.error : AppIcons.checkCircle,
                              size: 20,
                              color: isShort
                                  ? AppColors.danger
                                  : AppColors.success,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                isShort
                                    ? 'Kurang ${formatRupiah(-diff)}'
                                    : 'Kembalian ${formatRupiah(diff)}',
                                style: AppText.heading.copyWith(
                                  color: isShort
                                      ? AppColors.danger
                                      : AppColors.success,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          FloatingActionBar(
            label: 'Finalisasi Transaksi',
            onPressed: _loading ? null : _finalize,
          ),
        ],
      ),
    );
  }
}
