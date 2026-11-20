import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_status_badge.dart';

class BranchListScreen extends StatelessWidget {
  const BranchListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final service = MockDataService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Multi-Branch Network', style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt_outlined, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: service.branches.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final b = service.branches[index];

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: b.isCurrent ? AppColors.surfaceVariant : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: b.isCurrent ? AppColors.primary : AppColors.outline,
                  width: b.isCurrent ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(b.name, style: AppTypography.cardHeading.copyWith(fontSize: 15)),
                      if (b.isCurrent)
                        const AppStatusBadge(label: 'Active Terminal', type: BadgeType.success)
                      else
                        const AppStatusBadge(label: 'Online Hub', type: BadgeType.neutral),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${b.code} · ${b.location}', style: AppTypography.bodySmall),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("TODAY'S REVENUE", style: AppTypography.labelSmall),
                          const SizedBox(height: 2),
                          Text(CurrencyFormatter.format(b.todaySales), style: AppTypography.financialSmall),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text('INVENTORY', style: AppTypography.labelSmall),
                          const SizedBox(height: 2),
                          Text('${b.totalInventoryUnits} units', style: AppTypography.financialSmall),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('STAFF', style: AppTypography.labelSmall),
                          const SizedBox(height: 2),
                          Text('${b.staffCount} active', style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
