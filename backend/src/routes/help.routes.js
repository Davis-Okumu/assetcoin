// src/routes/help.routes.js

import { Router } from "express";
import { HelpController } from "../controllers/help.controller.js";
import { authMiddleware } from "../middlewares/auth.middleware.js";

const router = Router();

/**
 * HELP & EDUCATION ROUTES
 * Handles:
 * - Short guides for new users
 * - FAQs
 * - Contacting support
 */

// -----------------------------------------
// GET ALL GUIDES
// -----------------------------------------
/**
 * @route GET /help/guides
 * Retrieve a list of educational guides for users
 */
router.get("/guides", HelpController.getAllGuides);

// -----------------------------------------
// GET SPECIFIC GUIDE
// -----------------------------------------
/**
 * @route GET /help/guides/:id
 * Retrieve a specific guide by ID
 */
router.get("/guides/:id", HelpController.getGuideById);

// -----------------------------------------
// GET FAQS
// -----------------------------------------
/**
 * @route GET /help/faqs
 * Retrieve frequently asked questions
 */
router.get("/faqs", HelpController.getAllFaqs);

// -----------------------------------------
// CONTACT SUPPORT
// -----------------------------------------
/**
 * @route POST /help/support
 * Submit a support request
 * Body: { subject, message, optional attachment }
 */
router.post("/support", authMiddleware, HelpController.contactSupport);

export default router;
