import { Router } from 'express';
import healthRoutes from './healthRoutes.js';
import businessRoutes from './businessRoutes.js';

const apiRouter = Router();

// Health routes mounted directly at /api/health
apiRouter.use('/', healthRoutes);

// Version 1 API routes
apiRouter.use('/v1/businesses', businessRoutes);

export default apiRouter;
