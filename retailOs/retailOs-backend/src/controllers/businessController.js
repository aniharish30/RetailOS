import { BusinessService } from '../services/businessService.js';

export class BusinessController {
  /**
   * POST /api/v1/businesses
   * Registers a new business tenant
   */
  static async create(req, res, next) {
    try {
      const { name, slug } = req.body;
      const business = await BusinessService.createBusiness({ name, slug });

      return res.status(201).json({
        success: true,
        message: 'Business registered successfully.',
        data: business,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * GET /api/v1/businesses/:id
   * Retrieves business details by UUID
   */
  static async getById(req, res, next) {
    try {
      const { id } = req.params;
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
