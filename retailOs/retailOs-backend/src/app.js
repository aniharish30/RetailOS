import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import morgan from 'morgan';
import { config } from './config/env.js';
import apiRouter from './routes/index.js';
import { notFoundHandler, errorHandler } from './middleware/errorHandler.js';

const app = express();

// Security headers with Helmet
app.use(helmet());

// Cross-Origin Resource Sharing
app.use(
  cors({
    origin: config.corsOrigin === '*' ? '*' : config.corsOrigin.split(','),
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    // x-business-id is required: every tenant-scoped request (assistant,
    // purchases, future product/inventory routes) sends it, and browsers
    // block the request at preflight if the header is not allowed here.
    allowedHeaders: ['Content-Type', 'Authorization', 'x-business-id'],
  })
);

// HTTP request logging
app.use(morgan(config.isProduction ? 'combined' : 'dev'));

// Body parsing middleware
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true, limit: '2mb' }));

// Mount all API routes under /api
app.use('/api', apiRouter);

// Catch-all 404 handler
app.use(notFoundHandler);

// Centralized error handler
app.use(errorHandler);

export default app;
