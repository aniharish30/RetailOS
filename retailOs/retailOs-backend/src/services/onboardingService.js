import { prisma } from '../config/prisma.js';
import { BusinessService } from './businessService.js';

export class OnboardingService {
  /**
   * Onboards a business owner by creating:
   * 1. Business record
   * 2. Owner membership
   * 3. Default branch
   * All executed in a single atomic database transaction.
   * 
   * @param {Object} params
   * @param {string} params.userId Authenticated owner user ID
   * @param {string} params.name Business Name
   * @param {string} [params.category] Category (Supermarket, Grocery, etc.)
   * @param {string} [params.slug] Optional custom slug
   * @param {string} [params.branchName] Default branch name (defaults to 'Main Branch')
   * @param {string} [params.branchLocation] Branch location address
   * @param {string} [params.branchPhone] Branch phone contact
   * @param {string} [params.currency] Default currency code (INR)
   * @returns {Promise<{ business: Object, membership: Object, branch: Object }>}
   */
  static async onboardBusiness({
    userId,
    name,
    category = 'General Retail',
    slug = null,
    branchName = 'Main Branch',
    branchLocation = null,
    branchPhone = null,
    currency = 'INR',
  }) {
    if (!name || typeof name !== 'string' || name.trim().length < 2) {
      const err = new Error('Business name must be at least 2 characters long.');
      err.statusCode = 400;
      throw err;
    }

    // Verify user exists and is active
    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, isActive: true },
    });

    if (!user || !user.isActive) {
      const err = new Error('User account not found or deactivated.');
      err.statusCode = 403;
      throw err;
    }

    // Generate unique slug
    const finalSlug = await BusinessService.generateUniqueSlug(name, slug);

    // Execute atomic transaction
    return await prisma.$transaction(async (tx) => {
      // 1. Create Business
      const business = await tx.business.create({
        data: {
          name: name.trim(),
          slug: finalSlug,
          category: category ? category.trim() : null,
          currency: currency ? currency.trim().toUpperCase() : 'INR',
        },
      });

      // 2. Create Owner Membership
      // Set as default membership if user has no other default
      const hasDefaultMembership = await tx.membership.findFirst({
        where: { userId, isDefault: true },
        select: { id: true },
      });

      const membership = await tx.membership.create({
        data: {
          userId,
          businessId: business.id,
          role: 'OWNER',
          isDefault: !hasDefaultMembership,
        },
      });

      // 3. Create Default Branch
      const branchCode = 'BR-01';
      const branch = await tx.branch.create({
        data: {
          businessId: business.id,
          name: branchName ? branchName.trim() : 'Main Branch',
          code: branchCode,
          location: branchLocation ? branchLocation.trim() : null,
          phone: branchPhone ? branchPhone.trim() : null,
          isDefault: true,
        },
      });

      return {
        business,
        membership: {
          id: membership.id,
          role: membership.role,
          isDefault: membership.isDefault,
        },
        branch,
      };
    });
  }
}
