// src/controllers/help.controller.js

import HelpService from "../services/help.service.js";
import SupportService from "../services/support.service.js";

const HelpController = {
  /**
   * Get all help guides for new users
   * e.g., "What is Tokenization?", "How do I use my assets for liquidity?"
   */
  getGuides: async (req, res, next) => {
    try {
      const guides = await HelpService.getAllGuides();

      res.status(200).json({
        success: true,
        message: "Help guides retrieved successfully",
        data: { guides },
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Get FAQs
   * Optionally filter by category: "Account", "Trading", "Wallet"
   */
  getFaqs: async (req, res, next) => {
    try {
      const { category } = req.query;
      const faqs = await HelpService.getFaqs(category);

      res.status(200).json({
        success: true,
        message: "FAQs retrieved successfully",
        data: { faqs },
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Submit a support request / contact form
   */
  submitSupportRequest: async (req, res, next) => {
    try {
      const userId = req.user?.id || null; // anonymous allowed
      const { name, email, subject, message } = req.body;

      await SupportService.createTicket({
        userId,
        name,
        email,
        subject,
        message,
      });

      res.status(201).json({
        success: true,
        message: "Support request submitted successfully. Our team will contact you shortly.",
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Get all support tickets for a user (authenticated)
   */
  getUserTickets: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const tickets = await SupportService.getTicketsByUser(userId);

      res.status(200).json({
        success: true,
        message: "Support tickets retrieved successfully",
        data: { tickets },
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Get a specific support ticket details
   */
  getTicketById: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { id } = req.params;

      const ticket = await SupportService.getTicketById(id, userId);

      res.status(200).json({
        success: true,
        message: "Support ticket retrieved successfully",
        data: { ticket },
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Update a support ticket (e.g., user adds a message or admin updates status)
   */
  updateTicket: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { id } = req.params;
      const updates = req.body;

      const updatedTicket = await SupportService.updateTicket(id, userId, updates);

      res.status(200).json({
        success: true,
        message: "Support ticket updated successfully",
        data: { updatedTicket },
      });
    } catch (err) {
      next(err);
    }
  },
};

export default HelpController;
