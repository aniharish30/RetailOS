import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/app_button.dart';
import 'business_info_screen.dart';

class BusinessTypeScreen extends StatefulWidget {
  const BusinessTypeScreen({Key? key}) : super(key: key);

  @override
  State<BusinessTypeScreen> createState() => _BusinessTypeScreenState();
}

class _BusinessTypeScreenState extends State<BusinessTypeScreen> {
  String _selectedType = 'Supermarket';

  final List<Map<String, dynamic>> _types = [
    {
      'name': 'Supermarket',
      'desc': 'FMCG, packaged food, barcoded billing, batch expiry tracking',
      'icon': Icons.storefront_rounded,
    },
    {
      'name': 'Grocery store',
      'desc': 'Loose items, weighing scale integration, fruits & vegetables',
      'icon': Icons.local_grocery_store_rounded,
    },
    {
      'name': 'Clothing & Apparel',
      'desc': 'Size, colour, brand variants, barcode tags and seasonal racks',
      'icon': Icons.checkroom_rounded,
    },
    {
      'name': 'Electronics shop',
      'desc': 'Serial numbers, IMEI tracking, warranty periods and accessories',
      'icon': Icons.devices_other_rounded,
    },
    {
      'name': 'Wholesale distributor',
      'desc': 'Bulk volume pricing, carton tiers, B2B credit & GST invoices',
      'icon': Icons.warehouse_rounded,
    },
    {
      'name': 'General retail',
      'desc': 'Multi-category goods, gifts, stationery and standard billing',
      'icon': Icons.shopping_bag_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Step 1 of 3: Store Type', style: AppTypography.cardHeading),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What kind of retail business do you run?',
                style: AppTypography.displayMedium.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 6),
              Text(
                'RetailOS optimizes your POS speed, inventory units and invoices based on your store model.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView.separated(
                  itemCount: _types.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = _types[index];
                    final isSelected = _selectedType == item['name'];

                    return InkWell(
                      onTap: () => setState(() => _selectedType = item['name']),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.surfaceVariant : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.outline,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.15)
                                    : AppColors.secondaryBackground,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                item['icon'] as IconData,
                                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'] as String,
                                    style: AppTypography.cardHeading.copyWith(
                                      color: isSelected ? AppColors.textPrimary : AppColors.textPrimary,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['desc'] as String,
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Radio<String>(
                              value: item['name'] as String,
                              groupValue: _selectedType,
                              activeColor: AppColors.primary,
                              onChanged: (v) => setState(() => _selectedType = v!),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),
              AppButton(
                text: 'Continue with ${_selectedType}',
                width: double.infinity,
                height: 50,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BusinessInfoScreen(businessCategory: _selectedType),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
