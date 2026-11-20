import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/product.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';

class StockAdjustmentScreen extends StatefulWidget {
  final Product product;

  const StockAdjustmentScreen({Key? key, required this.product}) : super(key: key);

  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  final MockDataService _service = MockDataService();
  late TextEditingController _newQtyController;
  final TextEditingController _notesController = TextEditingController();

  String _reason = 'Physical Audit Discrepancy';
  final List<String> _reasons = [
    'Physical Audit Discrepancy',
    'Damaged / Expired Goods',
    'Supplier Inward Receipt',
    'Store Internal Consumption',
    'Customer Return to Shelf',
  ];

  @override
  void initState() {
    super.initState();
    _newQtyController = TextEditingController(text: widget.product.stock.toString());
  }

  void _saveAdjustment() {
    final newQty = int.tryParse(_newQtyController.text) ?? widget.product.stock;
    _service.updateProductStock(widget.product.id, newQty);

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Stock for ${widget.product.name} updated to $newQty ${widget.product.unit}'),
        backgroundColor: AppColors.surfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Stock Adjustment', style: AppTypography.cardHeading),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.product.name, style: AppTypography.cardHeading.copyWith(fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('SKU: ${widget.product.sku} · Category: ${widget.product.category}', style: AppTypography.bodySmall),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Current Recorded Stock', style: AppTypography.bodyMedium),
                        Text(
                          '${widget.product.stock} ${widget.product.unit}',
                          style: AppTypography.financialMedium.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              AppTextField(
                label: 'New Physical Quantity Verified *',
                hintText: 'Enter new quantity',
                keyboardType: TextInputType.number,
                controller: _newQtyController,
              ),

              const SizedBox(height: 16),

              Text('Adjustment Reason', style: AppTypography.label),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.inputBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outline),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _reason,
                    isExpanded: true,
                    dropdownColor: AppColors.surface,
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                    items: _reasons.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (v) => setState(() => _reason = v!),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              AppTextField(
                label: 'Audit Notes / Batch Reference',
                hintText: 'e.g. Recounted rack #3 by Arjun',
                controller: _notesController,
                maxLines: 2,
              ),

              const SizedBox(height: 32),

              AppButton(
                text: 'Save Stock Adjustment',
                width: double.infinity,
                height: 50,
                onPressed: _saveAdjustment,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
