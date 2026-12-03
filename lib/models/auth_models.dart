/// Models matching the real backend auth/onboarding response shapes.
///
/// Verified against the Express backend (authService.js /
/// onboardingService.js on the develop branch):
///
/// - register / login: data = { user: {...}, tokens: { accessToken, refreshToken } }
/// - refresh:          data = { accessToken, refreshToken }  (flat, no wrapper)
/// - me:               data = the user object directly
/// - onboarding:       data = { business: {...}, membership: {...}, branch: {...} }
///
/// A membership's business contains its branches. A freshly registered
/// user has `memberships: []` until onboarding completes.
library;

class AuthTokens {
  final String accessToken;
  final String refreshToken;

  const AuthTokens({required this.accessToken, required this.refreshToken});

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
    );
  }
}

class BranchSummary {
  final String id;
  final String name;
  final String? code;
  final String? location;
  final String? phone;
  final bool isDefault;

  const BranchSummary({
    required this.id,
    required this.name,
    this.code,
    this.location,
    this.phone,
    this.isDefault = false,
  });

  factory BranchSummary.fromJson(Map<String, dynamic> json) {
    return BranchSummary(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString(),
      location: json['location']?.toString(),
      phone: json['phone']?.toString(),
      isDefault: json['isDefault'] == true,
    );
  }
}

class BusinessSummary {
  final String id;
  final String name;
  final String slug;
  final String? category;
  final String currency;
  final List<BranchSummary> branches;

  const BusinessSummary({
    required this.id,
    required this.name,
    required this.slug,
    this.category,
    this.currency = 'INR',
    this.branches = const [],
  });

  factory BusinessSummary.fromJson(Map<String, dynamic> json) {
    final rawBranches = json['branches'];
    return BusinessSummary(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      category: json['category']?.toString(),
      currency: json['currency']?.toString() ?? 'INR',
      branches: rawBranches is List
          ? rawBranches
              .whereType<Map<String, dynamic>>()
              .map(BranchSummary.fromJson)
              .toList()
          : const [],
    );
  }

  BranchSummary? get defaultBranch {
    for (final branch in branches) {
      if (branch.isDefault) return branch;
    }
    return branches.isNotEmpty ? branches.first : null;
  }
}

class Membership {
  final String id;
  final String role;
  final bool isDefault;
  final BusinessSummary business;

  const Membership({
    required this.id,
    required this.role,
    required this.business,
    this.isDefault = false,
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    final rawBusiness = json['business'];
    return Membership(
      id: json['id']?.toString() ?? '',
      role: json['role']?.toString() ?? 'OWNER',
      isDefault: json['isDefault'] == true,
      business: rawBusiness is Map<String, dynamic>
          ? BusinessSummary.fromJson(rawBusiness)
          : const BusinessSummary(id: '', name: '', slug: ''),
    );
  }
}

class AppUser {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final bool isActive;
  final List<Membership> memberships;

  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.isActive = true,
    this.memberships = const [],
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawMemberships = json['memberships'];
    return AppUser(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString(),
      isActive: json['isActive'] != false,
      memberships: rawMemberships is List
          ? rawMemberships
              .whereType<Map<String, dynamic>>()
              .map(Membership.fromJson)
              .toList()
          : const [],
    );
  }

  bool get hasBusiness => memberships.isNotEmpty;

  Membership? get defaultMembership {
    for (final membership in memberships) {
      if (membership.isDefault) return membership;
    }
    return memberships.isNotEmpty ? memberships.first : null;
  }

  BusinessSummary? get currentBusiness => defaultMembership?.business;

  BranchSummary? get currentBranch => currentBusiness?.defaultBranch;

  String get firstName => name.trim().split(' ').first;
}

/// Result of a successful register/login call.
class AuthResult {
  final AppUser user;
  final AuthTokens tokens;

  const AuthResult({required this.user, required this.tokens});

  factory AuthResult.fromData(Map<String, dynamic> data) {
    final rawUser = data['user'];
    final rawTokens = data['tokens'];
    return AuthResult(
      user: rawUser is Map<String, dynamic>
          ? AppUser.fromJson(rawUser)
          : const AppUser(id: '', email: '', name: ''),
      tokens: rawTokens is Map<String, dynamic>
          ? AuthTokens.fromJson(rawTokens)
          : const AuthTokens(accessToken: '', refreshToken: ''),
    );
  }
}

/// Result of a successful POST /api/v1/onboarding/business call.
class OnboardingResult {
  final BusinessSummary business;
  final BranchSummary branch;
  final String membershipRole;

  const OnboardingResult({
    required this.business,
    required this.branch,
    this.membershipRole = 'OWNER',
  });

  factory OnboardingResult.fromData(Map<String, dynamic> data) {
    final rawBusiness = data['business'];
    final rawBranch = data['branch'];
    final rawMembership = data['membership'];
    return OnboardingResult(
      business: rawBusiness is Map<String, dynamic>
          ? BusinessSummary.fromJson(rawBusiness)
          : const BusinessSummary(id: '', name: '', slug: ''),
      branch: rawBranch is Map<String, dynamic>
          ? BranchSummary.fromJson(rawBranch)
          : const BranchSummary(id: '', name: ''),
      membershipRole: rawMembership is Map<String, dynamic>
          ? rawMembership['role']?.toString() ?? 'OWNER'
          : 'OWNER',
    );
  }
}
