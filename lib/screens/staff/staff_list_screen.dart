import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/staff.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/app_status_badge.dart';

class StaffListScreen extends StatelessWidget {
  const StaffListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final service = MockDataService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Staff & Role Permissions', style: AppTypography.cardHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: service.staffMembers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final s = service.staffMembers[index];

            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.surfaceVariant,
                    child: Text(
                      s.name.substring(0, 1),
                      style: AppTypography.cardHeading.copyWith(color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: AppTypography.cardHeading.copyWith(fontSize: 14)),
                        const SizedBox(height: 2),
                        Text('${s.roleDisplayName} · ${s.branch}', style: AppTypography.bodySmall),
                      ],
                    ),
                  ),
                  AppStatusBadge(
                    label: s.role.name.toUpperCase(),
                    type: s.role == StaffRole.owner ? BadgeType.success : BadgeType.info,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
