class Branch {
  final String id;
  final String name;
  final String code;
  final String location;
  final String contact;
  final double todaySales;
  final int totalInventoryUnits;
  final int staffCount;
  final bool isCurrent;

  const Branch({
    required this.id,
    required this.name,
    required this.code,
    required this.location,
    required this.contact,
    required this.todaySales,
    required this.totalInventoryUnits,
    required this.staffCount,
    this.isCurrent = false,
  });
}
