import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import 'payment_success_screen.dart';

class CheckoutModal extends StatefulWidget {
  const CheckoutModal({Key? key}) : super(key: key);

  @override
  State<CheckoutModal> createState() => _CheckoutModalState();
}

class _CheckoutModalState extends State<CheckoutModal> {
  final MockDataService _service = MockDataService();
  PaymentMethod _paymentMethod = PaymentMethod.upi;

  final _customerNameController = TextEditingController(text: 'Ramesh Kumar');
  final _customerPhoneController = TextEditingController(text: '+91 98450 12345');
  late TextEditingController _cashReceivedController;

  @override
  void initState() {
    super.initState();
    _cashReceivedController = TextEditingController(
      text: _service.cartGrandTotal.toStringAsFixed(0),
    );
  }

  void _processPayment() {
    final order = _service.completeSale(
      paymentMethod: _paymentMethod,
      customerName: _customerNameController.text.isNotEmpty ? _customerNameController.text : null,
      customerPhone: _customerPhoneController.text.isNotEmpty ? _customerPhoneController.text : null,
    );

    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentSuccessScreen(order: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grandTotal = _service.cartGrandTotal;
    final cashReceived = double.tryParse(_cashReceivedController.text) ?? grandTotal;
    final changeDue = (cashReceived - grandTotal).clamp(0.0, 99999.0);

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Finalize Payment', style: AppTypography.cardHeading.copyWith(fontSize: 18)),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Amount Highlight Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                    ),
                    child: Column(
                      children: [
                        Text('AMOUNT TO COLLECT', style: AppTypography.labelSmall),
                        const SizedBox(height: 6),
                        Text(
                          CurrencyFormatter.format(grandTotal),
                          style: AppTypography.financialLarge.copyWith(fontSize: 32, color: AppColors.primary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Includes ₹${_service.cartTaxTotal.toStringAsFixed(2)} GST tax',
                          style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Customer Details (Optional)
                  Text('Customer Information (Invoice Recipient)', style: AppTypography.label),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          hintText: 'Customer Name',
                          controller: _customerNameController,
                          prefixIcon: const Icon(Icons.person_outline_rounded, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppTextField(
                          hintText: 'Mobile No.',
                          keyboardType: TextInputType.phone,
                          controller: _customerPhoneController,
                          prefixIcon: const Icon(Icons.phone_outlined, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Payment Method Selectors
                  Text('Select Payment Tender', style: AppTypography.cardHeading),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(child: _buildPaymentOption(PaymentMethod.upi, 'UPI / QR', Icons.qr_code_rounded)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildPaymentOption(PaymentMethod.cash, 'Cash', Icons.payments_outlined)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildPaymentOption(PaymentMethod.card, 'Card / POS', Icons.credit_card_rounded)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildPaymentOption(PaymentMethod.split, 'Split Pay', Icons.call_split_rounded)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Cash Received & Change Calculations (when cash selected)
                  if (_paymentMethod == PaymentMethod.cash) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Cash Received:', style: AppTypography.bodySmall),
                              SizedBox(
                                width: 120,
                                child: TextField(
                                  controller: _cashReceivedController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.end,
                                  style: AppTypography.financialMedium,
                                  onChanged: (val) => setState(() {}),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Change Due to Customer:', style: AppTypography.cardHeading.copyWith(fontSize: 14)),
                              Text(
                                CurrencyFormatter.format(changeDue),
                                style: AppTypography.financialMedium.copyWith(color: AppColors.warning),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_paymentMethod == PaymentMethod.upi) ...[
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.qr_code_2_rounded,
                          size: 130,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Dynamic UPI QR code generated · Auto-confirming webhook active',
                        style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Charge Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.secondaryBackground,
              border: Border(top: BorderSide(color: AppColors.outline)),
            ),
            child: SafeArea(
              top: false,
              child: AppButton(
                text: 'Confirm & Complete Sale (${CurrencyFormatter.format(grandTotal)})',
                width: double.infinity,
                height: 52,
                icon: Icons.check_circle_rounded,
                onPressed: _processPayment,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(PaymentMethod method, String label, IconData icon) {
    final isSelected = _paymentMethod == method;

    return InkWell(
      onTap: () => setState(() => _paymentMethod = method),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outline,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: isSelected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
