import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_card.dart';
import 'profit_loss_screen.dart';
import '../dashboard/sales_analytics_screen.dart';
import '../inventory/inventory_screen.dart';
import '../expenses/expense_list_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Reports & Audit Analytics', style: AppTypography.cardHeading),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Financial & Operational Reports',
                style: AppTypography.displayMedium.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 4),
              Text(
                'Generate tax-compliant statements and operational audit logs.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 20),

              // Report Cards
              _buildReportTile(
                context,
                title: 'Profit & Loss Statement (P&L)',
                desc: 'Net sales revenue, COGS, gross margin & EBITDA breakdown',
                icon: Icons.account_balance_rounded,
                iconColor: AppColors.primary,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfitLossScreen()),
                  );
                },
              ),

              const SizedBox(height: 12),

              _buildReportTile(
                context,
                title: 'Sales & Revenue Trend Analysis',
                desc: 'Daily, weekly, and monthly growth trends and peak hours',
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.info,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SalesAnalyticsScreen()),
                  );
                },
              ),

              const SizedBox(height: 12),

              _buildReportTile(
                context,
                title: 'Inventory Valuation & Reorder Audit',
                desc: 'Total warehouse capital, slow-moving items & reorder list',
                icon: Icons.inventory_2_outlined,
                iconColor: AppColors.warning,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const InventoryScreen()),
                  );
                },
              ),

              const SizedBox(height: 12),

              _buildReportTile(
                context,
                title: 'Operating Expenses Ledger',
                desc: 'Store overheads, utilities, packing materials & vendor payouts',
                icon: Icons.receipt_long_rounded,
                iconColor: AppColors.error,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Export actions
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Batch Export Documents', style: AppTypography.cardHeading),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.error, size: 18),
                            label: const Text('Export PDF'),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('All monthly reports exported to consolidated PDF')),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.table_chart_outlined, color: AppColors.success, size: 18),
                            label: const Text('Export Excel'),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('All data sheets exported to XLSX format')),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportTile(
    BuildContext context, {
    required String title,
    required String desc,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.cardHeading.copyWith(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(desc, style: AppTypography.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
