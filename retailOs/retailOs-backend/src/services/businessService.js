import { prisma } from '../config/prisma.js';
import { slugify } from '../utils/slugify.js';

export class BusinessService {
  /**
   * Generates a guaranteed unique slug for a business name.
   * If base slug exists, appends numeric suffixes (-1, -2, etc.).
   * 
   * @param {string} name
   * @param {string|null} preferredSlug
   * @returns {Promise<string>}
   */
  static async generateUniqueSlug(name, preferredSlug = null) {
    const rawBase = preferredSlug ? slugify(preferredSlug) : slugify(name);
    const baseSlug = rawBase.length > 0 ? rawBase : 'business';

    // If preferred slug was provided by client, check availability directly
    if (preferredSlug) {
      const existing = await prisma.business.findUnique({
        where: { slug: baseSlug },
        select: { id: true },
      });

      if (existing) {
        const error = new Error(`A business with slug '${baseSlug}' already exists.`);
        error.statusCode = 409;
        throw error;
      }

      return baseSlug;
    }

    // Auto-generate: find unique candidate
    let candidate = baseSlug;
    let counter = 1;

    while (true) {
      const existing = await prisma.business.findUnique({
        where: { slug: candidate },
        select: { id: true },
      });

      if (!existing) {
        return candidate;
      }

      candidate = `${baseSlug}-${counter}`;
      counter++;

      // Safety guard against infinite loops
      if (counter > 1000) {
        candidate = `${baseSlug}-${Date.now().toString(36)}`;
        break;
      }
    }

    return candidate;
  }

  /**
   * Registers a new Business in the database.
   * 
   * @param {Object} params
   * @param {string} params.name
   * @param {string} [params.slug]
   * @returns {Promise<Object>}
   */
  static async createBusiness({ name, slug }) {
    const finalSlug = await this.generateUniqueSlug(name, slug);

    try {
      const business = await prisma.business.create({
        data: {
          name: name.trim(),
          slug: finalSlug,
        },
        select: {
          id: true,
          name: true,
          slug: true,
          createdAt: true,
        },
      });

      return business;
    } catch (error) {
      // Handle unique constraint race condition
      if (error.code === 'P2002') {
        const conflictErr = new Error(`A business with slug '${finalSlug}' already exists.`);
        conflictErr.statusCode = 409;
        throw conflictErr;
      }
      throw error;
    }
  }

  /**
   * Retrieves a business by its UUID.
   * 
   * @param {string} id
   * @returns {Promise<Object>}
   */
  static async getBusinessById(id) {
    const business = await prisma.business.findUnique({
      where: { id },
      select: {
        id: true,
        name: true,
        slug: true,
        createdAt: true,
      },
    });

    if (!business) {
      const notFoundErr = new Error(`Business with ID '${id}' was not found.`);
      notFoundErr.statusCode = 404;
      throw notFoundErr;
    }

    return business;
  }
}
