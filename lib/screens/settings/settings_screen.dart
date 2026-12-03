import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/auth_session_service.dart';
import '../../services/mock_data_service.dart';
import '../branches/branch_list_screen.dart';
import '../customers/customer_list_screen.dart';
import '../expenses/expense_list_screen.dart';
import '../sales/sales_history_screen.dart';
import '../staff/staff_list_screen.dart';
import '../suppliers/supplier_list_screen.dart';
import 'subscription_screen.dart';
import '../splash/welcome_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final service = MockDataService();
    // Real signed-in user/business from the session, when available.
    // Mock values remain only as a fallback for the not-yet-migrated
    // store modules.
    final session = context.watch<AuthSessionService>();
    final businessName = session.currentBusiness?.name ?? service.businessName;
    final branchName = session.currentBranch?.name ?? service.currentBranch;
    final ownerName = session.user?.name;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Store & App Settings', style: AppTypography.cardHeading),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Store Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.primaryContainer,
                      child: const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(businessName, style: AppTypography.cardHeading.copyWith(fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(ownerName != null ? 'Owner: $ownerName' : 'Owner', style: AppTypography.bodySmall),
                          const SizedBox(height: 2),
                          Text(branchName, style: AppTypography.labelSmall.copyWith(color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text('Store Modules & Operations', style: AppTypography.label),
              const SizedBox(height: 8),

              _buildSettingsTile(
                icon: Icons.history_rounded,
                title: 'Sales & Invoices History',
                subtitle: 'View, search and reprint previous orders',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SalesHistoryScreen()),
                  );
                },
              ),

              _buildSettingsTile(
                icon: Icons.people_outline_rounded,
                title: 'Customer Directory & Loyalty',
                subtitle: 'Customer purchase histories and balance tabs',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CustomerListScreen()),
                  );
                },
              ),

              _buildSettingsTile(
                icon: Icons.business_outlined,
                title: 'Suppliers & Purchase Orders',
                subtitle: 'Vendor contact books and incoming inventory POs',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SupplierListScreen()),
                  );
                },
              ),

              _buildSettingsTile(
                icon: Icons.money_off_csred_rounded,
                title: 'Store Expenses & Outgoings',
                subtitle: 'Utilities, staff wages, overheads tracking',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
                  );
                },
              ),

              _buildSettingsTile(
                icon: Icons.badge_outlined,
                title: 'Staff Roles & Access Permissions',
                subtitle: 'Manage owner, manager, cashier and inventory roles',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StaffListScreen()),
                  );
                },
              ),

              _buildSettingsTile(
                icon: Icons.alt_route_rounded,
                title: 'Multi-Branch Management',
                subtitle: 'Manage branches across Indiranagar, Jayanagar, Whitefield',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BranchListScreen()),
                  );
                },
              ),

              const SizedBox(height: 20),

              Text('Subscription & App Config', style: AppTypography.label),
              const SizedBox(height: 8),

              _buildSettingsTile(
                icon: Icons.workspace_premium_rounded,
                title: 'SaaS Subscription Plan',
                subtitle: 'RetailOS Growth Pro (Renews Nov 2026)',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                  );
                },
              ),

              _buildSettingsTile(
                icon: Icons.print_outlined,
                title: 'Hardware & Thermal Printers',
                subtitle: '80mm Bluetooth ESC/POS printer configured',
                onTap: () {},
              ),

              _buildSettingsTile(
                icon: Icons.dark_mode_outlined,
                title: 'Display Theme',
                subtitle: 'RetailOS Emerald Charcoal (Dark)',
                trailing: Text('Active', style: AppTypography.labelSmall.copyWith(color: AppColors.primary)),
                onTap: () {},
              ),

              const SizedBox(height: 24),

              // Log out: revokes the refresh token on the server and
              // clears the local session before returning to Welcome.
              InkWell(
                onTap: () async {
                  await context.read<AuthSessionService>().signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (route) => false,
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Sign Out of Store',
                        style: AppTypography.cardHeading.copyWith(color: AppColors.error, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: AppTypography.cardHeading.copyWith(fontSize: 14)),
        subtitle: Text(subtitle, style: AppTypography.bodySmall),
        trailing: trailing ?? const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      ),
    );
  }
}
