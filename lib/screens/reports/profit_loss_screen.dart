import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';

class ProfitLossScreen extends StatelessWidget {
  const ProfitLossScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final service = MockDataService();

    // Financial calculations as required by Section 8 Screen 52:
    // Clearly distinguish sales revenue from profit and tax collected:
    // Net sales excluding tax
    // Cost of goods sold
    // Gross profit
    // Operating expenses
    // Net operating profit
    final double grossRevenue = service.todaySales * 28.5; // Monthly projection
    final double gstCollected = grossRevenue * 0.082; // Average GST
    final double netSalesExTax = grossRevenue - gstCollected;
    final double cogs = netSalesExTax * 0.72; // Cost of goods sold (~72%)
    final double grossProfit = netSalesExTax - cogs;
    final double operatingExpenses = 42500.00; // Rent, staff salaries, electricity
    final double netOperatingProfit = grossProfit - operatingExpenses;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profit & Loss (P&L)', style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('P&L Financial Statement exported to PDF')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Net Operating Profit
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('NET OPERATING PROFIT (EBITDA)', style: AppTypography.labelSmall),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.format(netOperatingProfit),
                      style: AppTypography.financialLarge.copyWith(fontSize: 30, color: AppColors.primary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Net store profit after COGS, store rent, salaries and electricity.',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Comprehensive P&L Breakdown
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Financial Ledger Breakdown', style: AppTypography.cardHeading),
                    const SizedBox(height: 16),

                    _buildLedgerRow('Gross Billing Revenue (with GST)', CurrencyFormatter.format(grossRevenue), isBold: true),
                    const SizedBox(height: 8),
                    _buildLedgerRow('Less: GST Output Tax Collected', '- ${CurrencyFormatter.format(gstCollected)}', isMuted: true),
                    const Divider(height: 20),
                    _buildLedgerRow('1. Net Sales (Excluding Tax)', CurrencyFormatter.format(netSalesExTax), isPrimary: true),
                    const SizedBox(height: 12),
                    _buildLedgerRow('2. Cost of Goods Sold (COGS)', '- ${CurrencyFormatter.format(cogs)}', isError: true),
                    const Divider(height: 20),
                    _buildLedgerRow('3. Gross Trading Margin', CurrencyFormatter.format(grossProfit), isBold: true),
                    const SizedBox(height: 12),
                    _buildLedgerRow('4. Operating Expenses (Rent, Bills)', '- ${CurrencyFormatter.format(operatingExpenses)}', isError: true),
                    const Divider(height: 24),
                    _buildLedgerRow('NET OPERATING STORE PROFIT', CurrencyFormatter.format(netOperatingProfit), isPrimary: true, isBold: true),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              AppButton(
                text: 'Export Certified P&L Excel Statement',
                variant: AppButtonVariant.secondary,
                width: double.infinity,
                height: 48,
                icon: Icons.table_chart_outlined,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('CA audit spreadsheet generated (.xlsx)')),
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

  Widget _buildLedgerRow(
    String label,
    String value, {
    bool isBold = false,
    bool isPrimary = false,
    bool isError = false,
    bool isMuted = false,
  }) {
    Color color = AppColors.textPrimary;
    if (isPrimary) color = AppColors.primary;
    if (isError) color = AppColors.error;
    if (isMuted) color = AppColors.textMuted;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
              color: color,
            ),
          ),
        ),
        Text(
          value,
          style: AppTypography.financialSmall.copyWith(
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
