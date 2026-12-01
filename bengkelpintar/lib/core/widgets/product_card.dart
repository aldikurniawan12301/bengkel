import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import '../utils/formatters.dart';
import 'product_image.dart';
import 'qty_stepper.dart';
import 'status_badge.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    this.fotoUrl,
    this.category,
    this.stock,
    this.stockStatus = AppStatus.stokAman,
    this.quantity = 0,
    this.minimumQuantity = 0,
    this.onAdd,
    this.onQuantityChanged,
    this.onTap,
  });

  final String name;
  final num price;
  final String? fotoUrl;
  final String? category;
  final int? stock;
  final AppStatus stockStatus;
  final int quantity;
  final int minimumQuantity;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onQuantityChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final showStockBadge = stockStatus != AppStatus.stokAman;
    final disabled = stockStatus == AppStatus.stokHabis;
    return Container(
      decoration: BoxDecoration(
        color: disabled ? AppColors.surfaceRaised : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: quantity > 0 ? AppColors.primary : AppColors.border,
          width: quantity > 0
              ? AppSpacing.selectedBorderWidth
              : AppSpacing.borderWidth,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 116,
                    width: double.infinity,
                    child: ProductImage(
                      fotoUrl: fotoUrl,
                      category: category,
                      borderRadius: 0,
                      showBorder: false,
                    ),
                  ),
                  if (showStockBadge)
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: StatusBadge(status: stockStatus),
                    ),
                ],
              ),
              const Divider(height: 1),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.subheading.copyWith(height: 1.25),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatRupiah(price),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.transactionAmount.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (stock != null)
                            Expanded(
                              child: Text(
                                'Stok $stock',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.bodySmall,
                              ),
                            )
                          else
                            const Spacer(),
                          if (onAdd != null || quantity > 0)
                            quantity == 0
                                ? _addButton(disabled: disabled)
                                : FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: QtyStepper(
                                      value: quantity,
                                      minimum: minimumQuantity,
                                      onChanged: onQuantityChanged ?? (_) {},
                                    ),
                                  ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addButton({bool disabled = false}) => SizedBox(
    width: AppSpacing.circleSmall,
    height: AppSpacing.circleSmall,
    child: IconButton(
      onPressed: disabled ? null : onAdd,
      tooltip: 'Tambah ke draft',
      icon: const Icon(
        AppIcons.addRounded,
        size: AppSpacing.iconSmall,
        color: AppColors.surface,
      ),
      color: AppColors.surface,
      style: IconButton.styleFrom(
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        foregroundColor: AppColors.surface,
        backgroundColor: AppColors.primary,
        disabledBackgroundColor: AppColors.disabled,
        disabledForegroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
      ),
    ),
  );
}
