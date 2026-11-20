import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../services/mock_data_service.dart';

class SupplierListScreen extends StatelessWidget {
  const SupplierListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final service = MockDataService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Suppliers & Vendors', style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_outlined, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: service.suppliers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final s = service.suppliers[index];

            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.name, style: AppTypography.cardHeading.copyWith(fontSize: 14)),
                      Text(
                        'Total: ${CurrencyFormatter.formatCompact(s.totalPurchased)}',
                        style: AppTypography.financialSmall.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(s.companyName, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('${s.phone} · ${s.email}', style: AppTypography.labelSmall),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
