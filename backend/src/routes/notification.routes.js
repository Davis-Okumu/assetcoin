// src/routes/notification.routes.js

import { Router } from "express";
import NotificationController from "../controllers/notification.controller.js";
import authMiddleware from "../middlewares/auth.middleware.js";

const router = Router();

/**
 * NOTIFICATION ROUTES
 * Handles:
 * - Fetching user notifications
 * - Filtering by type: System, Trading, Wallet
 * - Marking notifications as viewed/read
 * - Optional: deleting notifications
 */

// -----------------------------------------
// GET UNREAD COUNT
// -----------------------------------------
/**
 * @route GET /notifications/unread-count
 * Returns count of unread notifications
 */
router.get("/unread-count", authMiddleware.authenticateUser, NotificationController.getUnreadCount);

// -----------------------------------------
// MARK ALL AS READ
// -----------------------------------------
/**
 * @route PUT /notifications/mark-all-read
 * Marks all notifications as read
 */
router.put("/mark-all-read", authMiddleware.authenticateUser, NotificationController.markAllAsRead);

// -----------------------------------------
// DELETE ALL NOTIFICATIONS
// -----------------------------------------
/**
 * @route DELETE /notifications/all
 * Deletes all notifications for the user
 */
router.delete("/all", authMiddleware.authenticateUser, NotificationController.deleteAllNotifications);

// -----------------------------------------
// UPDATE NOTIFICATION PREFERENCES
// -----------------------------------------
/**
 * @route PUT /notifications/preferences
 * Update notification preferences (email, SMS, in-app)
 */
router.put("/preferences", authMiddleware.authenticateUser, NotificationController.updatePreferences);

// -----------------------------------------
// CREATE NOTIFICATION (Admin/System)
// -----------------------------------------
/**
 * @route POST /notifications
 * Create a new notification
 */
router.post("/", authMiddleware.authenticateUser, NotificationController.createNotification);

// -----------------------------------------
// GET ALL NOTIFICATIONS (with filters)
// -----------------------------------------
/**
 * @route GET /notifications
 * Returns all notifications for the logged-in user
 * Query params: page, limit, unreadOnly, type
 */
router.get("/", authMiddleware.authenticateUser, NotificationController.listNotifications);

// -----------------------------------------
// MARK NOTIFICATION AS READ
// -----------------------------------------
/**
 * @route PUT /notifications/:id/read
 * Marks a specific notification as read
 */
router.put("/:id/read", authMiddleware.authenticateUser, NotificationController.markAsRead);

// -----------------------------------------
// GET NOTIFICATION BY ID
// -----------------------------------------
/**
 * @route GET /notifications/:id
 * Get a specific notification
 */
router.get("/:id", authMiddleware.authenticateUser, NotificationController.getNotificationById);

// -----------------------------------------
// DELETE NOTIFICATION
// -----------------------------------------
/**
 * @route DELETE /notifications/:id
 * Deletes a notification for the user
 */
router.delete("/:id", authMiddleware.authenticateUser, NotificationController.deleteNotification);

export default router;