import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/dashed_divider.dart';
import '../../data/models/pengaturan_bengkel.dart';
import '../../data/models/transaksi.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.transaction, this.settings});
  final Transaksi transaction;
  final PengaturanBengkel? settings;

  Future<void> _share() async {
    final workshop =
        settings ??
        const PengaturanBengkel(
          id: 1,
          nama: 'Bengkel Maju Jaya',
          alamat: 'Jl. Merdeka No. 12, Bandung',
          telepon: '0812-3456-7890',
        );
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (_) => pw.Column(
          children: [
            pw.Text(workshop.nama),
            pw.Text(workshop.alamat),
            pw.Text(transaction.nomor),
            pw.Text(
              transaction.namaPelanggan.trim().isEmpty
                  ? 'Pelanggan Umum'
                  : transaction.namaPelanggan,
            ),
            if (transaction.platNomor.trim().isNotEmpty)
              pw.Text(transaction.platNomor),
            for (final item in transaction.items)
              pw.Text('${item.nama} ${item.jumlah} x ${item.hargaSatuan}'),
            pw.Text('TOTAL ${transaction.total}'),
          ],
        ),
      ),
    );
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: '${transaction.nomor}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerName = transaction.namaPelanggan.trim().isEmpty
        ? 'Pelanggan Umum'
        : transaction.namaPelanggan.trim();
    final plate = transaction.platNomor.trim();

    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          BlueHeader(
            title: 'Transaksi Berhasil',
            type: BlueHeaderType.h2,
            onBack: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: AppInsets.page(
                context,
                top: AppSpacing.contentTopGap,
                bottom: AppSpacing.xl,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: AppColors.successSoft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.cardPadding,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            AppIcons.checkCircle,
                            color: AppColors.success,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Pembayaran Lunas',
                            style: AppText.subheading.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            settings?.nama ?? 'Bengkel Maju Jaya',
                            textAlign: TextAlign.center,
                            style: AppText.heading,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            settings?.alamat ?? 'Jl. Merdeka No. 12, Bandung',
                            textAlign: TextAlign.center,
                            style: AppText.bodySmall,
                          ),
                          Text(
                            settings?.telepon ?? '0812-3456-7890',
                            textAlign: TextAlign.center,
                            style: AppText.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const DashedDivider(),
                          const SizedBox(height: AppSpacing.md),
                          _ReceiptMetaRow(
                            label: 'No. Transaksi',
                            value: transaction.nomor,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _ReceiptMetaRow(
                            label: 'Tanggal',
                            value: formatTanggalIndonesia(transaction.waktu),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _ReceiptMetaRow(
                            label: 'Pelanggan',
                            value: plate.isEmpty
                                ? customerName
                                : '$customerName ($plate)',
                          ),
                          if (transaction.metodeBayar != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _ReceiptMetaRow(
                              label: 'Metode',
                              value: transaction.metodeBayar!.toUpperCase(),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          const DashedDivider(),
                          const SizedBox(height: AppSpacing.md),
                          for (final item in transaction.items)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.nama,
                                          style: AppText.subheading,
                                        ),
                                        Text(
                                          '${item.jumlah} × ${formatRupiah(item.hargaSatuan)}',
                                          style: AppText.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    formatRupiah(item.subtotal),
                                    style: AppText.transactionAmount,
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          const DashedDivider(),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Total',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.heading,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    formatRupiah(transaction.total),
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
                          if (transaction.jumlahDibayar != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _ReceiptMetaRow(
                              label: 'Dibayar',
                              value: formatRupiah(transaction.jumlahDibayar!),
                            ),
                          ],
                          if (transaction.kembalian != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _ReceiptMetaRow(
                              label: 'Kembalian',
                              value: formatRupiah(transaction.kembalian!),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Terima kasih telah mempercayakan motor Anda kepada kami.',
                            textAlign: TextAlign.center,
                            style: AppText.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.md,
              AppSpacing.pageMargin,
              AppInsets.bottom(context, extra: AppSpacing.md),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppButton.primary(
                    label: 'Bagikan PDF',
                    icon: AppIcons.share,
                    onPressed: _share,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton.secondary(
                    label: 'Selesai',
                    onPressed: () => Navigator.popUntil(
                      context,
                      ModalRoute.withName(AppRoutes.home),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptMetaRow extends StatelessWidget {
  const _ReceiptMetaRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: AppText.bodySmall),
      const SizedBox(width: AppSpacing.md),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: AppText.bodySmall.copyWith(
            color: AppColors.textTitle,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}
