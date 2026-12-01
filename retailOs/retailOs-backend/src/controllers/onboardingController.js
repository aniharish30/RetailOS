import { OnboardingService } from '../services/onboardingService.js';

export class OnboardingController {
  /**
   * POST /api/v1/onboarding/business
   * Creates Business profile, Owner membership, and default Branch in a single transaction.
   */
  static async onboardBusiness(req, res, next) {
    try {
      const { name, category, slug, branchName, branchLocation, branchPhone, currency } = req.body;
      const userId = req.user.id;

      const result = await OnboardingService.onboardBusiness({
        userId,
        name,
        category,
        slug,
        branchName,
        branchLocation,
        branchPhone,
        currency,
      });

      return res.status(201).json({
        success: true,
        message: 'Business, owner membership, and default branch created successfully.',
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }
}
