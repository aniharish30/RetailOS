import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_metric_card.dart';
import '../../widgets/app_status_badge.dart';
import 'stock_adjustment_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({Key? key}) : super(key: key);

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final MockDataService _service = MockDataService();

  @override
  Widget build(BuildContext context) {
    final totalProducts = _service.products.length;
    final totalUnits = _service.products.fold(0, (sum, p) => sum + p.stock);
    final lowStock = _service.products.where((p) => p.isLowStock).length;
    final outOfStock = _service.products.where((p) => p.isOutOfStock).length;
    final totalInventoryValue = _service.products.fold(0.0, (sum, p) => sum + (p.purchasePrice * p.stock));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Inventory & Stock Audit', style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Metric cards
              Row(
                children: [
                  Expanded(
                    child: AppMetricCard(
                      title: 'TOTAL INVENTORY VALUE',
                      value: CurrencyFormatter.formatCompact(totalInventoryValue),
                      comparisonText: 'at cost price',
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppMetricCard(
                      title: 'TOTAL UNITS IN STORE',
                      value: '$totalUnits',
                      comparisonText: 'across $totalProducts SKUs',
                      icon: Icons.inventory_2_outlined,
                      iconColor: AppColors.info,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('$lowStock SKUs', style: AppTypography.cardHeading.copyWith(color: AppColors.warning), overflow: TextOverflow.ellipsis),
                                Text('Low Stock Alerts', style: AppTypography.bodySmall, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.error.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.cancel_outlined, color: AppColors.error, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('$outOfStock SKUs', style: AppTypography.cardHeading.copyWith(color: AppColors.error), overflow: TextOverflow.ellipsis),
                                Text('Out of Stock', style: AppTypography.bodySmall, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Stock Items List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Stock Ledger by SKU', style: AppTypography.cardHeading),
                  Text('Showing all items', style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted)),
                ],
              ),

              const SizedBox(height: 12),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _service.products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final p = _service.products[index];

                  return InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => StockAdjustmentScreen(product: p)),
                      ).then((_) => setState(() {}));
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, style: AppTypography.cardHeading.copyWith(fontSize: 14)),
                                const SizedBox(height: 2),
                                Text('SKU: ${p.sku} · Cost: ${CurrencyFormatter.format(p.purchasePrice)}', style: AppTypography.bodySmall),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${p.stock} ${p.unit}', style: AppTypography.financialMedium.copyWith(fontSize: 15)),
                              const SizedBox(height: 4),
                              if (p.isOutOfStock)
                                const AppStatusBadge(label: 'Out of Stock', type: BadgeType.error)
                              else if (p.isLowStock)
                                const AppStatusBadge(label: 'Low Stock', type: BadgeType.warning)
                              else
                                const AppStatusBadge(label: 'Optimal', type: BadgeType.success),
                            ],
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.edit_note_rounded, size: 20, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
