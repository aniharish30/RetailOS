import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import 'invoice_screen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final Order order;

  const PaymentSuccessScreen({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              const Spacer(),

              // Success Icon
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.35),
                      blurRadius: 28,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.check_rounded, color: AppColors.primary, size: 48),
                ),
              ),

              const SizedBox(height: 24),

              Text('Payment Successful', style: AppTypography.displayMedium),
              const SizedBox(height: 6),
              Text(
                'Transaction confirmed and stock deducted in real-time.',
                style: AppTypography.bodySmall,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 28),

              // Transaction Receipt Card
              AppCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Amount Paid', style: AppTypography.bodySmall),
                        Text(
                          CurrencyFormatter.format(order.grandTotal),
                          style: AppTypography.financialLarge.copyWith(fontSize: 22, color: AppColors.primary),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _buildRow('Invoice Number', order.invoiceNumber),
                    const SizedBox(height: 8),
                    _buildRow('Payment Tender', order.paymentMethod.name.toUpperCase()),
                    const SizedBox(height: 8),
                    _buildRow('Customer', order.customerName ?? 'Walk-in'),
                    const SizedBox(height: 8),
                    _buildRow('Date & Time', dateFormat.format(order.date)),
                    const SizedBox(height: 8),
                    _buildRow('Branch', order.branchName),
                  ],
                ),
              ),

              const Spacer(),

              // Action Buttons
              AppButton(
                text: 'View & Print Tax Invoice',
                width: double.infinity,
                height: 50,
                icon: Icons.receipt_long_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => InvoiceScreen(order: order)),
                  );
                },
              ),

              const SizedBox(height: 12),

              AppButton(
                text: 'Start New Billing Sale',
                variant: AppButtonVariant.outline,
                width: double.infinity,
                height: 50,
                icon: Icons.add_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),

              const SizedBox(height: 12),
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
