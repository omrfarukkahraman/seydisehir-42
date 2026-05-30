class AppUser {
  final String id;
  final String role; // "user" veya "business"
  final String? businessId;
  final String? businessName;
  final int couponQuota;
  final int totalSavings;
  final List<String> usedCoupons;

  AppUser({
    required this.id,
    required this.role,
    this.businessId,
    this.businessName,
    required this.couponQuota,
    required this.totalSavings,
    required this.usedCoupons,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic>? data) {
    if (data == null) {
      return AppUser(
        id: id,
        role: 'user',
        totalSavings: 0,
        usedCoupons: const [],
        couponQuota: 0,
        businessId: null,
        businessName: null,
      );
    }

    return AppUser(
      id: id,
      role: data['role'] ?? 'user',
      totalSavings: (data['totalSavings'] ?? 0) as int,
      usedCoupons: List<String>.from(data['usedCoupons'] ?? []),
      couponQuota: (data['couponQuota'] ?? 0) as int,
      businessId: data['businessId'],
      businessName: data['businessName'],
    );
  }
}