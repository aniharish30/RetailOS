import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order.dart';
import '../../widgets/app_button.dart';

class InvoiceScreen extends StatelessWidget {
  final Order order;

  const InvoiceScreen({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Tax Invoice', style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20),
            tooltip: 'Share WhatsApp / Email',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Invoice shared via WhatsApp / SMS')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.print_outlined, size: 20),
            tooltip: 'Print Thermal Receipt',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Dispatched to 80mm Bluetooth Thermal Printer')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.terminal_rounded, color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(height: 10),
                      Text('HARISH SUPERMARKET', style: AppTypography.cardHeading.copyWith(fontSize: 18, letterSpacing: 1.0)),
                      const SizedBox(height: 3),
                      Text('100 Feet Road, HAL 2nd Stage, Indiranagar, Bangalore - 560038', style: AppTypography.bodySmall, textAlign: TextAlign.center),
                      const SizedBox(height: 2),
                      Text('GSTIN: 29AABCU9603R1ZX · Ph: +91 80 4123 9000', style: AppTypography.labelSmall),
                    ],
                  ),
                ),

                const Divider(height: 28),

                // Meta Info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('INVOICE NO.', style: AppTypography.labelSmall),
                        const SizedBox(height: 2),
                        Text(order.invoiceNumber, style: AppTypography.financialSmall),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('DATE & TIME', style: AppTypography.labelSmall),
                        const SizedBox(height: 2),
                        Text(dateFormat.format(order.date), style: AppTypography.bodySmall),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CUSTOMER', style: AppTypography.labelSmall),
                        const SizedBox(height: 2),
                        Text(order.customerName ?? 'Walk-in Customer', style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('CASHIER', style: AppTypography.labelSmall),
                        const SizedBox(height: 2),
                        Text(order.cashierName, style: AppTypography.bodySmall),
                      ],
                    ),
                  ],
                ),

                const Divider(height: 28),

                // Items Header
                Row(
                  children: [
                    Expanded(flex: 5, child: Text('ITEM / DESC', style: AppTypography.labelSmall)),
                    Expanded(flex: 2, child: Text('QTY', style: AppTypography.labelSmall, textAlign: TextAlign.center)),
                    Expanded(flex: 3, child: Text('RATE', style: AppTypography.labelSmall, textAlign: TextAlign.right)),
                    Expanded(flex: 3, child: Text('TOTAL', style: AppTypography.labelSmall, textAlign: TextAlign.right)),
                  ],
                ),

                const SizedBox(height: 8),

                // Items Rows
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: order.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final item = order.items[index];
                    return Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.product.name, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary), maxLines: 1),
                              Text('${item.product.taxRate}% GST', style: AppTypography.labelSmall.copyWith(fontSize: 9)),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text('${item.quantity}', style: AppTypography.bodySmall, textAlign: TextAlign.center),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(CurrencyFormatter.format(item.unitPrice), style: AppTypography.bodySmall, textAlign: TextAlign.right),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(CurrencyFormatter.format(item.totalWithTax), style: AppTypography.financialSmall.copyWith(fontSize: 12), textAlign: TextAlign.right),
                        ),
                      ],
                    );
                  },
                ),

                const Divider(height: 24),

                // Calculations
                _buildMathRow('Subtotal (Excl. Tax)', CurrencyFormatter.format(order.subtotal)),
                const SizedBox(height: 6),
                _buildMathRow('Tax (SGST + CGST)', CurrencyFormatter.format(order.taxTotal)),
                if (order.discountTotal > 0) ...[
                  const SizedBox(height: 6),
                  _buildMathRow('Discount Applied', '- ${CurrencyFormatter.format(order.discountTotal)}'),
                ],
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('GRAND TOTAL', style: AppTypography.cardHeading.copyWith(fontSize: 16)),
                    Text(
                      CurrencyFormatter.format(order.grandTotal),
                      style: AppTypography.financialLarge.copyWith(fontSize: 22, color: AppColors.primary),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                Text(
                  'Tendered via ${order.paymentMethod.name.toUpperCase()} · Status: COMPLETED',
                  style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                ),

                const SizedBox(height: 28),

                // Footer
                Center(
                  child: Column(
                    children: [
                      Text('Thank you for shopping at Harish Supermarket!', style: AppTypography.bodySmall),
                      const SizedBox(height: 4),
                      Text('Powered by RetailOS Enterprise POS', style: AppTypography.labelSmall.copyWith(color: AppColors.primary)),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                AppButton(
                  text: 'Download PDF Invoice',
                  variant: AppButtonVariant.secondary,
                  width: double.infinity,
                  height: 48,
                  icon: Icons.download_rounded,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tax invoice PDF saved to device downloads')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMathRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall),
        Text(value, style: AppTypography.financialSmall.copyWith(fontSize: 13)),
      ],
    );
  }
}
