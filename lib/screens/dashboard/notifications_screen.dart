import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_status_badge.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'Low Stock Alert: Cooking Oil 1L',
        'desc': 'Only 8 bottles left in stock. Reorder threshold is 12 bottles.',
        'time': '10 mins ago',
        'type': BadgeType.warning,
        'tag': 'Inventory',
        'icon': Icons.warning_amber_rounded,
      },
      {
        'title': 'Critical Stock: Fresh Milk 500ml',
        'desc': 'Remaining inventory is 4 pouches. Immediate supplier PO recommended.',
        'time': '25 mins ago',
        'type': BadgeType.error,
        'tag': 'Stock Out',
        'icon': Icons.error_outline_rounded,
      },
      {
        'title': 'High Value Sale Completed',
        'desc': 'Invoice INV-2026-1024 paid for ₹1,260.00 via UPI.',
        'time': '42 mins ago',
        'type': BadgeType.success,
        'tag': 'Billing',
        'icon': Icons.check_circle_outline_rounded,
      },
      {
        'title': 'Staff Login: Sneha Rao',
        'desc': 'Cashier register session opened at POS Terminal #1.',
        'time': '2 hours ago',
        'type': BadgeType.info,
        'tag': 'Staff',
        'icon': Icons.person_pin_circle_outlined,
      },
      {
        'title': 'Daily GST Report Auto-Generated',
        'desc': 'Sales summary with tax breakdown prepared for e-filing.',
        'time': '5 hours ago',
        'type': BadgeType.neutral,
        'tag': 'Tax Report',
        'icon': Icons.receipt_long_rounded,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Activity & Notifications', style: AppTypography.cardHeading),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'Mark all read',
              style: AppTypography.labelSmall.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final n = notifications[index];

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(n['icon'] as IconData, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppStatusBadge(
                            label: n['tag'] as String,
                            type: n['type'] as BadgeType,
                          ),
                          Text(
                            n['time'] as String,
                            style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        n['title'] as String,
                        style: AppTypography.cardHeading.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n['desc'] as String,
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
