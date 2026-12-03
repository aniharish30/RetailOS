import '../core/network/api_client.dart';
import '../models/auth_models.dart';

/// Talks to the backend onboarding endpoint:
///
/// - POST /api/v1/onboarding/business (authenticated)
///
/// The backend creates the Business, the OWNER membership and the
/// default Branch in a single database transaction. This service only
/// sends the request and parses the real result — it never creates or
/// simulates any of those records locally.
class OnboardingService {
  final ApiClient api;

  OnboardingService(this.api);

  Future<OnboardingResult> createBusiness({
    required String name,
    required String category,
    String? branchName,
    String? branchLocation,
    String? branchPhone,
    String currency = 'INR',
  }) async {
    final data = await api.post(
      '/api/v1/onboarding/business',
      body: {
        'name': name,
        'category': category,
        if (branchName != null && branchName.isNotEmpty)
          'branchName': branchName,
        if (branchLocation != null && branchLocation.isNotEmpty)
          'branchLocation': branchLocation,
        if (branchPhone != null && branchPhone.isNotEmpty)
          'branchPhone': branchPhone,
        'currency': currency,
      },
    );

    return OnboardingResult.fromData(data);
  }
}
