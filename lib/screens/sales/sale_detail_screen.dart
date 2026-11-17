import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../pos/invoice_screen.dart';

class SaleDetailScreen extends StatelessWidget {
  final Order order;

  const SaleDetailScreen({Key? key, required this.order}) : super(key: key);

  void _showRefundDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Process Refund / Return', style: AppTypography.cardHeading),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Initiating refund for ${order.invoiceNumber}. Total refundable amount: ${CurrencyFormatter.format(order.grandTotal)}.',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: 16),
            Text('Reason for Return:', style: AppTypography.label),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text('Customer Request / Item Return', style: AppTypography.bodySmall),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: AppTypography.labelSmall),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Refund of ${CurrencyFormatter.format(order.grandTotal)} recorded. Inventory restocked.'),
                  backgroundColor: AppColors.surfaceVariant,
                ),
              );
            },
            child: const Text('Confirm Refund', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(order.invoiceNumber, style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_rounded, size: 20),
            tooltip: 'View Invoice',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => InvoiceScreen(order: order)),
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
              // Summary card
              AppCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sale Total', style: AppTypography.labelSmall),
                        Text(CurrencyFormatter.format(order.grandTotal), style: AppTypography.financialLarge.copyWith(color: AppColors.primary)),
                      ],
                    ),
                    const Divider(height: 20),
                    _buildRow('Status', 'Completed (Paid)'),
                    const SizedBox(height: 8),
                    _buildRow('Payment Tender', order.paymentMethod.name.toUpperCase()),
                    const SizedBox(height: 8),
                    _buildRow('Customer', order.customerName ?? 'Walk-in Customer'),
                    const SizedBox(height: 8),
                    _buildRow('Date & Time', dateFormat.format(order.date)),
                    const SizedBox(height: 8),
                    _buildRow('Store Terminal', order.branchName),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Items sold
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Items Sold (${order.items.length})', style: AppTypography.cardHeading),
                    const SizedBox(height: 12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: order.items.length,
                      separatorBuilder: (_, __) => const Divider(height: 14),
                      itemBuilder: (context, index) {
                        final item = order.items[index];

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.name, style: AppTypography.cardHeading.copyWith(fontSize: 13)),
                                Text('${item.quantity}x @ ${CurrencyFormatter.format(item.unitPrice)} each', style: AppTypography.bodySmall),
                              ],
                            ),
                            Text(CurrencyFormatter.format(item.totalWithTax), style: AppTypography.financialSmall),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Refund Option
              AppButton(
                text: 'Process Return / Refund',
                variant: AppButtonVariant.danger,
                width: double.infinity,
                height: 48,
                icon: Icons.undo_rounded,
                onPressed: () => _showRefundDialog(context),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String title, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTypography.bodySmall),
        Text(val, style: AppTypography.cardHeading.copyWith(fontSize: 13)),
      ],
    );
  }
}
