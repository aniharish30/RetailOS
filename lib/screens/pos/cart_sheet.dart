import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_button.dart';
import 'checkout_modal.dart';

class CartSheet extends StatefulWidget {
  const CartSheet({Key? key}) : super(key: key);

  @override
  State<CartSheet> createState() => _CartSheetState();
}

class _CartSheetState extends State<CartSheet> {
  final MockDataService _service = MockDataService();

  @override
  Widget build(BuildContext context) {
    final cart = _service.cart;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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
                Row(
                  children: [
                    const Icon(Icons.shopping_cart_outlined, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text('Current Order Cart', style: AppTypography.cardHeading),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${cart.length} items',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (cart.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      _service.clearCart();
                      setState(() {});
                    },
                    child: Text(
                      'Clear',
                      style: AppTypography.labelSmall.copyWith(color: AppColors.error),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Cart Items List
          Expanded(
            child: cart.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.remove_shopping_cart_outlined, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text('POS Cart is empty', style: AppTypography.cardHeading),
                        const SizedBox(height: 4),
                        Text('Tap any product to add it to this billing session', style: AppTypography.bodySmall),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: cart.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final item = cart[index];

                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style: AppTypography.cardHeading.copyWith(fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${CurrencyFormatter.format(item.unitPrice)} each · ${item.product.taxRate}% GST',
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          // Quantity Stepper
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.inputBackground,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.outline),
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _service.updateQuantity(index, item.quantity - 1);
                                    });
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(Icons.remove_rounded, size: 16, color: AppColors.textSecondary),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    '${item.quantity}',
                                    style: AppTypography.financialSmall.copyWith(fontSize: 13),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _service.updateQuantity(index, item.quantity + 1);
                                    });
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            CurrencyFormatter.format(item.totalWithTax),
                            style: AppTypography.financialMedium.copyWith(fontSize: 14),
                          ),
                        ],
                      );
                    },
                  ),
          ),

          // Bill Summary & Checkout Button
          if (cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                border: Border(top: BorderSide(color: AppColors.outline)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal', style: AppTypography.bodySmall),
                        Text(CurrencyFormatter.format(_service.cartSubtotal), style: AppTypography.financialSmall),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total GST Tax', style: AppTypography.bodySmall),
                        Text(CurrencyFormatter.format(_service.cartTaxTotal), style: AppTypography.financialSmall),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Payable', style: AppTypography.cardHeading.copyWith(fontSize: 16)),
                        Text(
                          CurrencyFormatter.format(_service.cartGrandTotal),
                          style: AppTypography.financialLarge.copyWith(fontSize: 22, color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      text: 'Proceed to Checkout (${CurrencyFormatter.format(_service.cartGrandTotal)})',
                      width: double.infinity,
                      height: 52,
                      icon: Icons.payments_rounded,
                      onPressed: () {
                        Navigator.of(context).pop();
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const CheckoutModal(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
