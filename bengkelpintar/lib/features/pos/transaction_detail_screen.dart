import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/role/role_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/floating_action_bar.dart';
import '../../core/widgets/list_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/transaksi.dart';

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.transaction});
  final Transaksi transaction;

  @override
  Widget build(BuildContext context) {
    final isFinal = transaction.status == 'final';
    final isMechanic = context.read<RoleProvider?>()?.role == UserRole.mechanic;
    final showAction = !(isFinal && isMechanic);
    final customerName = transaction.namaPelanggan.trim().isEmpty
        ? 'Pelanggan Umum'
        : transaction.namaPelanggan.trim();
    final plate = transaction.platNomor.trim();

    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          BlueHeader(
            title: 'Detail Transaksi',
            type: BlueHeaderType.h3,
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
                  title: transaction.nomor,
                  subtitle:
                      '$customerName${plate.isEmpty ? '' : ' · $plate'}\n${formatTanggalIndonesia(transaction.waktu)}',
                  trailing: StatusBadge(
                    status: isFinal ? AppStatus.finalised : AppStatus.draft,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Daftar Item (${transaction.items.length})',
                  style: AppText.heading,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final item in transaction.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListCard(
                      title: item.nama,
                      subtitle:
                          '${item.jumlah} × ${formatRupiah(item.hargaSatuan)}',
                      trailing: Text(
                        formatRupiah(item.subtotal),
                        style: AppText.transactionAmount,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    boxShadow: AppColors.cardShadow,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.cardPadding,
                    vertical: AppSpacing.lg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: AppText.heading.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      Text(
                        formatRupiah(transaction.total),
                        style: AppText.title.copyWith(
                          color: AppColors.surface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showAction)
            FloatingActionBar(
              label: isFinal ? 'Lihat Nota' : 'Finalisasi',
              icon: isFinal ? AppIcons.receiptLong : AppIcons.arrowForward,
              onPressed: () => Navigator.pushNamed(
                context,
                isFinal ? AppRoutes.receipt : AppRoutes.finalize,
                arguments: transaction,
              ),
            ),
        ],
      ),
    );
  }
}
