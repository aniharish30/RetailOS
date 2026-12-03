import { Router } from 'express';
import healthRoutes from './healthRoutes.js';
import authRoutes from './authRoutes.js';
import onboardingRoutes from './onboardingRoutes.js';
import businessRoutes from './businessRoutes.js';
import assistantRoutes from './assistantRoutes.js';

const apiRouter = Router();

// Health check mounted directly at /api/health
apiRouter.use('/', healthRoutes);

// Version 1 API routes
apiRouter.use('/v1/auth', authRoutes);
apiRouter.use('/v1/onboarding', onboardingRoutes);
apiRouter.use('/v1/businesses', businessRoutes);
apiRouter.use('/v1/assistant', assistantRoutes);

import purchaseRoutes from './purchaseRoutes.js';

export default apiRouter;

// Register purchase routes under /v1/purchases
apiRouter.use('/v1/purchases', purchaseRoutes);
