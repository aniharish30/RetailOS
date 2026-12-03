import { assistantService } from '../services/assistant/assistantService.js';

/**
 * Controller for the RetailOS AI Assistant endpoints.
 *
 * All routes sit behind `authenticate` + `requireMembership`, so
 * req.user, req.membership, req.business and req.businessId are
 * verified server-side before this controller runs. The tenant context
 * used for data tools comes ONLY from that verified membership.
 */
export class AssistantController {
  // GET /v1/assistant/status
  static async status(req, res) {
    res.json({
      success: true,
      data: { available: assistantService.isAvailable() },
    });
  }

  // POST /v1/assistant/chat  { message, screen?, branchId?, history? }
  static async chat(req, res, next) {
    try {
      const { message, screen, branchId, history } = req.body ?? {};

      // The optional branchId is display context only: it must belong
      // to the verified business, otherwise it is ignored.
      let branchName = null;
      if (branchId && Array.isArray(req.business?.branches)) {
        const branch = req.business.branches.find((b) => b.id === branchId);
        if (branch) branchName = branch.name;
      }

      const { reply, usedTools } = await assistantService.chat({
        message,
        screen: typeof screen === 'string' ? screen : undefined,
        history: Array.isArray(history) ? history : [],
        context: {
          userName: req.user.name,
          role: req.membership.role,
          businessId: req.businessId,
          businessName: req.business.name,
          branchName,
        },
      });

      res.json({
        success: true,
        data: { reply, usedTools },
      });
    } catch (err) {
      next(err);
    }
  }
}
