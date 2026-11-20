import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/expense.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_metric_card.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({Key? key}) : super(key: key);

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final MockDataService _service = MockDataService();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  void _showAddExpenseDialog() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String category = 'Utilities';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('Record Store Expense', style: AppTypography.cardHeading),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                style: AppTypography.bodyMedium,
                decoration: const InputDecoration(labelText: 'Expense Title (e.g. Electricity Bill)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                style: AppTypography.bodyMedium,
                decoration: const InputDecoration(labelText: 'Amount (INR ₹)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: AppTypography.labelSmall),
            ),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amountCtrl.text) ?? 0.0;
                if (titleCtrl.text.isNotEmpty && amt > 0) {
                  _service.expenses.insert(
                    0,
                    Expense(
                      id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
                      title: titleCtrl.text,
                      category: category,
                      amount: amt,
                      date: DateTime.now(),
                      paymentMethod: 'UPI / Direct Bank',
                    ),
                  );
                  setState(() {});
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Save Expense'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalExpenses = _service.expenses.fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Store Expenses', style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 24, color: AppColors.primary),
            onPressed: _showAddExpenseDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppMetricCard(
                title: 'TOTAL MONTHLY OPERATING EXPENSES',
                value: CurrencyFormatter.format(totalExpenses),
                comparisonText: 'recorded store outgoings',
                icon: Icons.money_off_rounded,
                iconColor: AppColors.error,
              ),

              const SizedBox(height: 20),

              Text('Expense Ledger', style: AppTypography.cardHeading),
              const SizedBox(height: 10),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _service.expenses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final e = _service.expenses[index];

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.title, style: AppTypography.cardHeading.copyWith(fontSize: 14)),
                            const SizedBox(height: 3),
                            Text('${e.category} · ${_dateFormat.format(e.date)}', style: AppTypography.bodySmall),
                          ],
                        ),
                        Text(
                          CurrencyFormatter.format(e.amount),
                          style: AppTypography.financialMedium.copyWith(color: AppColors.error, fontSize: 14),
                        ),
                      ],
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
