enum StaffRole { owner, manager, cashier, inventoryStaff }

class Staff {
  final String id;
  final String name;
  final String email;
  final String phone;
  final StaffRole role;
  final String branch;
  final bool isActive;
  final DateTime joinedDate;

  const Staff({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.branch,
    this.isActive = true,
    required this.joinedDate,
  });

  String get roleDisplayName {
    switch (role) {
      case StaffRole.owner:
        return 'Store Owner';
      case StaffRole.manager:
        return 'Branch Manager';
      case StaffRole.cashier:
        return 'Head Cashier';
      case StaffRole.inventoryStaff:
        return 'Inventory Clerk';
    }
  }
}
