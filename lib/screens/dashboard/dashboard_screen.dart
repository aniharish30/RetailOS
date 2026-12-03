import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order.dart';
import '../../services/auth_session_service.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_metric_card.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_chart.dart';
import '../../widgets/app_status_badge.dart';
import 'sales_analytics_screen.dart';
import 'notifications_screen.dart';
import '../products/add_product_screen.dart';
import '../inventory/inventory_screen.dart';
import '../main_shell.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final MockDataService _service = MockDataService();

  final List<RevenueChartPoint> _weeklyPoints = const [
    RevenueChartPoint('Mon', 62400),
    RevenueChartPoint('Tue', 68900),
    RevenueChartPoint('Wed', 71200),
    RevenueChartPoint('Thu', 75240),
    RevenueChartPoint('Fri', 84590),
    RevenueChartPoint('Sat', 94100),
    RevenueChartPoint('Sun', 98300),
  ];

  @override
  void initState() {
    super.initState();
    _service.addListener(_onServiceUpdate);
  }

  @override
  void dispose() {
    _service.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  // Identity shown in the header/greeting. Real values come from the
  // authenticated session; mock values are only a fallback until the
  // dashboard's own data modules are migrated to the API.
  String _displayBusinessName = '';
  String _displayBranchName = '';
  String _displayFirstName = '';
  String _displayInitials = '';

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthSessionService>();
    _displayBusinessName =
        session.currentBusiness?.name ?? _service.businessName;
    _displayBranchName =
        session.currentBranch?.name ?? _service.currentBranch;
    _displayFirstName = session.user?.firstName ?? 'Harish';
    final fullName = session.user?.name ?? 'Harish Kumar';
    _displayInitials = fullName
        .trim()
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    final lowStockItems = _service.products.where((p) => p.isLowStock || p.isOutOfStock).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 600));
            setState(() {});
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header
                _buildHeader(context),

                const SizedBox(height: 20),

                // Greeting & Financial Pulse
                _buildGreetingSection(),

                const SizedBox(height: 16),

                // Primary Financial Metrics Grid
                _buildMetricsGrid(),

                const SizedBox(height: 20),

                // Quick Action Bar
                _buildQuickActions(context),

                const SizedBox(height: 20),

                // Revenue Performance Chart
                _buildRevenueChartSection(context),

                const SizedBox(height: 20),

                // Low Stock Alerts (if any)
                if (lowStockItems.isNotEmpty) ...[
                  _buildLowStockAlerts(context, lowStockItems),
                  const SizedBox(height: 20),
                ],

                // Recent Transactions
                _buildRecentTransactionsSection(),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Business Brand & Branch Pill
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.terminal_rounded, size: 14, color: AppColors.primary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _displayBusinessName,
                      style: AppTypography.cardHeading.copyWith(fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.store_rounded, size: 12, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      _displayBranchName,
                      style: AppTypography.labelSmall.copyWith(color: AppColors.primary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: AppColors.textMuted),
                ],
              ),
            ],
          ),
        ),

        // Action Icons
        Row(
          children: [
            IconButton(
              icon: Stack(
                children: [
                  const Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 22),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                );
              },
            ),
            const SizedBox(width: 4),
            CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.surfaceVariant,
              child: Text(
                _displayInitials,
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGreetingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good morning, $_displayFirstName',
          style: AppTypography.pageHeading.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 2),
        Text(
          'Store trading performance is running +12.4% ahead of yesterday.',
          style: AppTypography.bodySmall,
        ),
      ],
    );
  }

  Widget _buildMetricsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AppMetricCard(
                title: "TODAY'S SALES",
                value: CurrencyFormatter.format(_service.todaySales),
                percentageChange: _service.salesGrowthPct,
                comparisonText: 'vs yesterday',
                icon: Icons.payments_rounded,
                iconColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppMetricCard(
                title: 'TOTAL ORDERS',
                value: _service.todayOrdersCount.toString(),
                percentageChange: 8.1,
                comparisonText: 'billed orders',
                icon: Icons.receipt_long_rounded,
                iconColor: AppColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppMetricCard(
                title: 'GROSS PROFIT',
                value: CurrencyFormatter.format(_service.grossProfit),
                percentageChange: 15.2,
                comparisonText: 'margin ~22%',
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppMetricCard(
                title: 'AVG ORDER VALUE',
                value: CurrencyFormatter.format(_service.averageOrderValue),
                percentageChange: 3.8,
                comparisonText: 'per invoice',
                icon: Icons.shopping_basket_rounded,
                iconColor: AppColors.warning,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionBtn(
            context,
            title: 'New Sale',
            icon: Icons.add_shopping_cart_rounded,
            isPrimary: true,
            onTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 2)),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildActionBtn(
            context,
            title: 'Add Product',
            icon: Icons.add_box_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddProductScreen()),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildActionBtn(
            context,
            title: 'Inventory',
            icon: Icons.inventory_2_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const InventoryScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionBtn(
    BuildContext context, {
    required String title,
    required IconData icon,
    bool isPrimary = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPrimary ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: isPrimary ? const Color(0xFF101312) : AppColors.textPrimary,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: AppTypography.labelSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: isPrimary ? const Color(0xFF101312) : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChartSection(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly Sales Performance', style: AppTypography.cardHeading),
                  const SizedBox(height: 2),
                  Text('Trailing 7-day revenue trend', style: AppTypography.bodySmall),
                ],
              ),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SalesAnalyticsScreen()),
                  );
                },
                child: Row(
                  children: [
                    Text('Analytics', style: AppTypography.labelSmall.copyWith(color: AppColors.primary)),
                    const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppRevenueChart(points: _weeklyPoints, height: 130),
        ],
      ),
    );
  }

  Widget _buildLowStockAlerts(BuildContext context, List lowStockItems) {
    return AppCard(
      backgroundColor: AppColors.surface,
      border: Border.all(color: AppColors.warning.withOpacity(0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Low Stock Alerts (${lowStockItems.length})',
                        style: AppTypography.cardHeading,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const AppStatusBadge(label: 'Action Needed', type: BadgeType.warning),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: lowStockItems.take(2).map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.secondaryBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: AppTypography.cardHeading.copyWith(fontSize: 13)),
                          Text('SKU: ${item.sku} · Min: ${item.minStock}', style: AppTypography.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      '${item.stock} left',
                      style: AppTypography.financialSmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsSection() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Transactions', style: AppTypography.cardHeading),
              Text(
                'Live Feed',
                style: AppTypography.labelSmall.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _service.recentOrders.length,
            separatorBuilder: (_, __) => const Divider(height: 16),
            itemBuilder: (context, index) {
              final order = _service.recentOrders[index];

              return Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      order.paymentMethod == PaymentMethod.upi
                          ? Icons.qr_code_rounded
                          : order.paymentMethod == PaymentMethod.card
                              ? Icons.credit_card_rounded
                              : Icons.account_balance_wallet_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.customerName ?? 'Walk-in Customer', style: AppTypography.cardHeading.copyWith(fontSize: 14)),
                        Text('${order.invoiceNumber} · ${order.totalItemCount} items', style: AppTypography.bodySmall),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.format(order.grandTotal),
                        style: AppTypography.financialMedium.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      const AppStatusBadge(label: 'Paid', type: BadgeType.success),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
