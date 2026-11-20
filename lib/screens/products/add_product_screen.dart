import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/product.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final MockDataService _service = MockDataService();

  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _stockController = TextEditingController(text: '20');
  final _minStockController = TextEditingController(text: '5');

  String _selectedCategory = 'Grocery & Staples';
  String _unit = 'units';
  double _taxRate = 5.0;

  final List<String> _categories = [
    'Grocery & Staples',
    'Dairy & Eggs',
    'Beverages',
    'Apparel',
    'Electronics',
    'General retail',
  ];

  final List<String> _units = ['units', 'kg', 'g', 'L', 'ml', 'pcs', 'pack', 'box'];

  void _saveProduct() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter product name')),
      );
      return;
    }

    final pPrice = double.tryParse(_purchasePriceController.text) ?? 100.0;
    final sPrice = double.tryParse(_sellingPriceController.text) ?? 140.0;
    final stock = int.tryParse(_stockController.text) ?? 10;
    final minStock = int.tryParse(_minStockController.text) ?? 5;

    final newProduct = Product(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text,
      category: _selectedCategory,
      sku: _skuController.text.isNotEmpty ? _skuController.text : 'SKU-${DateTime.now().millisecond}',
      barcode: _barcodeController.text.isNotEmpty ? _barcodeController.text : '8901030${DateTime.now().millisecond}',
      purchasePrice: pPrice,
      sellingPrice: sPrice,
      taxRate: _taxRate,
      stock: stock,
      minStock: minStock,
      unit: _unit,
    );

    _service.addProduct(newProduct);

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Product "${newProduct.name}" added successfully'),
        backgroundColor: AppColors.surfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Add New Product', style: AppTypography.cardHeading),
        actions: [
          TextButton(
            onPressed: _saveProduct,
            child: Text(
              'Save',
              style: AppTypography.cardHeading.copyWith(color: AppColors.primary, fontSize: 15),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Name & Category
              AppTextField(
                label: 'Product Name *',
                hintText: 'e.g. Organic Almonds 500g',
                controller: _nameController,
              ),

              const SizedBox(height: 16),

              Text('Category', style: AppTypography.label),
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
                    value: _selectedCategory,
                    isExpanded: true,
                    dropdownColor: AppColors.surface,
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                    items: _categories.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'SKU Code',
                      hintText: 'e.g. NUT-ALM-50',
                      controller: _skuController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Barcode',
                      hintText: '890103...',
                      controller: _barcodeController,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner_rounded, size: 20, color: AppColors.primary),
                        onPressed: () {
                          _barcodeController.text = '8901030998811';
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),

              Text('Pricing & Tax (INR)', style: AppTypography.cardHeading),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Cost / Purchase Price',
                      hintText: '₹0.00',
                      keyboardType: TextInputType.number,
                      controller: _purchasePriceController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Selling / MRP Price *',
                      hintText: '₹0.00',
                      keyboardType: TextInputType.number,
                      controller: _sellingPriceController,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('GST Tax Rate', style: AppTypography.label),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppColors.inputBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<double>(
                              value: _taxRate,
                              isExpanded: true,
                              dropdownColor: AppColors.surface,
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                              items: const [
                                DropdownMenuItem(value: 0.0, child: Text('0% (Exempt)')),
                                DropdownMenuItem(value: 5.0, child: Text('5% GST')),
                                DropdownMenuItem(value: 12.0, child: Text('12% GST')),
                                DropdownMenuItem(value: 18.0, child: Text('18% GST')),
                                DropdownMenuItem(value: 28.0, child: Text('28% Luxury')),
                              ],
                              onChanged: (v) => setState(() => _taxRate = v!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Unit of Measure', style: AppTypography.label),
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
                              value: _unit,
                              isExpanded: true,
                              dropdownColor: AppColors.surface,
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                              items: _units.map((u) {
                                return DropdownMenuItem(value: u, child: Text(u));
                              }).toList(),
                              onChanged: (v) => setState(() => _unit = v!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),

              Text('Inventory & Minimum Stock Alerts', style: AppTypography.cardHeading),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Opening Stock Units',
                      hintText: '20',
                      keyboardType: TextInputType.number,
                      controller: _stockController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Low Stock Alert At',
                      hintText: '5',
                      keyboardType: TextInputType.number,
                      controller: _minStockController,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              AppButton(
                text: 'Save & Publish Product',
                width: double.infinity,
                height: 50,
                onPressed: _saveProduct,
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
