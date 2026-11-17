import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_chart.dart';

class SalesAnalyticsScreen extends StatefulWidget {
  const SalesAnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<SalesAnalyticsScreen> createState() => _SalesAnalyticsScreenState();
}

class _SalesAnalyticsScreenState extends State<SalesAnalyticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<RevenueChartPoint> _dailyData = const [
    RevenueChartPoint('09:00', 8200),
    RevenueChartPoint('11:00', 16400),
    RevenueChartPoint('13:00', 29000),
    RevenueChartPoint('15:00', 43200),
    RevenueChartPoint('17:00', 58900),
    RevenueChartPoint('19:00', 74200),
    RevenueChartPoint('21:00', 84590),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Sales & Revenue Analytics', style: AppTypography.cardHeading),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period Selector Tabs
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.outline),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelColor: const Color(0xFF101312),
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w700),
                  tabs: const [
                    Tab(text: 'Daily'),
                    Tab(text: 'Weekly'),
                    Tab(text: 'Monthly'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Hero Metric Card
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Sales Volume', style: AppTypography.label),
                    const SizedBox(height: 8),
                    Text('₹84,590.00', style: AppTypography.financialLarge.copyWith(fontSize: 32)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.arrow_upward_rounded, size: 14, color: AppColors.success),
                        const SizedBox(width: 4),
                        Text(
                          '+12.42% growth vs yesterday',
                          style: AppTypography.labelSmall.copyWith(color: AppColors.success, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    AppRevenueChart(points: _dailyData, height: 160),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Category Sales Breakdown
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sales Distribution by Category', style: AppTypography.cardHeading),
                    const SizedBox(height: 16),
                    _buildCategoryRow('Grocery & Staples', '₹42,300.00', '50.0%', AppColors.primary),
                    const SizedBox(height: 12),
                    _buildCategoryRow('Apparel & Clothing', '₹18,200.00', '21.5%', AppColors.info),
                    const SizedBox(height: 12),
                    _buildCategoryRow('Dairy & Cold Storage', '₹14,190.00', '16.7%', AppColors.warning),
                    const SizedBox(height: 12),
                    _buildCategoryRow('Electronics & Tech', '₹9,900.00', '11.8%', const Color(0xFF9D65FF)),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Payment Split
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payment Method Breakdown', style: AppTypography.cardHeading),
                    const SizedBox(height: 16),
                    _buildCategoryRow('UPI (QR / PhonePe / GPay)', '₹52,400.00', '61.9%', AppColors.primary),
                    const SizedBox(height: 12),
                    _buildCategoryRow('Credit & Debit Cards', '₹21,800.00', '25.8%', AppColors.info),
                    const SizedBox(height: 12),
                    _buildCategoryRow('Cash on Counter', '₹10,390.00', '12.3%', AppColors.textSecondary),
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

  Widget _buildCategoryRow(String name, String amount, String pct, Color dotColor) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(name, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
        ),
        Text(pct, style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted)),
        const SizedBox(width: 12),
        Text(amount, style: AppTypography.financialSmall.copyWith(fontSize: 13)),
      ],
    );
  }
}
