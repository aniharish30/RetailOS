import { BusinessService } from '../services/businessService.js';

export class BusinessController {
  /**
   * GET /api/v1/businesses/:id
   * Retrieves business details by UUID.
   * Members only: requireMembership verified the x-business-id header,
   * and it must be the same business as the one being read.
   */
  static async getById(req, res, next) {
    try {
      const { id } = req.params;

      if (req.businessId !== id) {
        return res.status(403).json({
          success: false,
          error: 'Forbidden',
          message: 'Access denied. You do not have membership in this business organization.',
        });
      }

      const business = await BusinessService.getBusinessById(id);

      return res.status(200).json({
        success: true,
        data: business,
      });
    } catch (error) {
      next(error);
    }
  }
}
