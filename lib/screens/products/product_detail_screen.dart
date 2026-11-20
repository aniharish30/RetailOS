import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/product.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_status_badge.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final service = MockDataService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(product.name, style: AppTypography.cardHeading, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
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
              // Header Card
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppStatusBadge(label: product.category, type: BadgeType.info),
                        if (product.isOutOfStock)
                          const AppStatusBadge(label: 'Out of Stock', type: BadgeType.error)
                        else if (product.isLowStock)
                          const AppStatusBadge(label: 'Low Stock', type: BadgeType.warning)
                        else
                          const AppStatusBadge(label: 'Healthy Stock', type: BadgeType.success),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(product.name, style: AppTypography.displayMedium.copyWith(fontSize: 22)),
                    const SizedBox(height: 6),
                    Text('SKU: ${product.sku} · Barcode: ${product.barcode}', style: AppTypography.bodySmall),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SELLING PRICE', style: AppTypography.labelSmall),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.format(product.sellingPrice), style: AppTypography.financialLarge),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('COST PRICE', style: AppTypography.labelSmall),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.format(product.purchasePrice), style: AppTypography.financialMedium),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Gross Margin', style: AppTypography.bodySmall),
                        Text(
                          '${product.margin.toStringAsFixed(1)}%',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text('Tax (GST)', style: AppTypography.bodySmall),
                        Text('${product.taxRate}%', style: AppTypography.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Stock Status Card
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Stock & Inventory Level', style: AppTypography.cardHeading),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Available Quantity', style: AppTypography.bodyMedium),
                        Text(
                          '${product.stock} ${product.unit}',
                          style: AppTypography.financialLarge.copyWith(
                            fontSize: 20,
                            color: product.isLowStock ? AppColors.warning : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Reorder Threshold', style: AppTypography.bodySmall),
                        Text('${product.minStock} ${product.unit}', style: AppTypography.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Product Variants (if clothing / sized product)
              if (product.variants.isNotEmpty) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Product Variants (${product.variants.length})', style: AppTypography.cardHeading),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: product.variants.length,
                        separatorBuilder: (_, __) => const Divider(height: 14),
                        itemBuilder: (context, index) {
                          final v = product.variants[index];
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(v.name, style: AppTypography.cardHeading.copyWith(fontSize: 13)),
                                  Text(v.sku, style: AppTypography.bodySmall),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(CurrencyFormatter.format(v.price), style: AppTypography.financialSmall),
                                  const SizedBox(width: 12),
                                  AppStatusBadge(label: '${v.stock} in stock', type: BadgeType.neutral),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Quick Actions
              AppButton(
                text: 'Add to POS Billing Cart',
                width: double.infinity,
                height: 50,
                icon: Icons.add_shopping_cart_rounded,
                onPressed: () {
                  service.addToCart(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added 1x ${product.name} to POS Cart'),
                      backgroundColor: AppColors.surfaceVariant,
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
