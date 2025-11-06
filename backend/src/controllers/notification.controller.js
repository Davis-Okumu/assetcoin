// src/controllers/notification.controller.js
import NotificationService from "../services/notification.service.js";

const NotificationController = {
  // -------------------------------
  // 1. List notifications (with pagination & optional unread filter)
  // -------------------------------
  listNotifications: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { page = 1, limit = 20, unreadOnly = false, type } = req.query;

      const notifications = await NotificationService.getUserNotifications(userId, {
        page: parseInt(page),
        limit: parseInt(limit),
        unreadOnly: unreadOnly === 'true',
        type, // optional filter by type: "system", "trading", "wallet"
      });

      res.status(200).json({
        success: true,
        message: "Notifications retrieved successfully",
        data: { notifications },
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 2. Get unread notification count
  // -------------------------------
  getUnreadCount: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const count = await NotificationService.getUnreadCount(userId);

      res.status(200).json({
        success: true,
        message: "Unread count retrieved successfully",
        data: { count },
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 3. Mark a notification as read
  // -------------------------------
  markAsRead: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { id } = req.params;

      await NotificationService.markAsRead(id, userId);

      res.status(200).json({
        success: true,
        message: "Notification marked as read",
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 4. Mark all notifications as read
  // -------------------------------
  markAllAsRead: async (req, res, next) => {
    try {
      const userId = req.user.id;

      await NotificationService.markAllAsRead(userId);

      res.status(200).json({
        success: true,
        message: "All notifications marked as read",
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 5. Get notification by ID
  // -------------------------------
  getNotificationById: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { id } = req.params;

      const notification = await NotificationService.getNotificationById(id, userId);

      res.status(200).json({
        success: true,
        message: "Notification retrieved successfully",
        data: { notification },
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 6. Delete a notification
  // -------------------------------
  deleteNotification: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { id } = req.params;

      await NotificationService.deleteNotification(id, userId);

      res.status(200).json({
        success: true,
        message: "Notification deleted successfully",
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 7. Delete all notifications
  // -------------------------------
  deleteAllNotifications: async (req, res, next) => {
    try {
      const userId = req.user.id;

      await NotificationService.deleteAllNotifications(userId);

      res.status(200).json({
        success: true,
        message: "All notifications deleted successfully",
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 8. Update notification preferences
  // -------------------------------
  updatePreferences: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const preferences = req.body;

      await NotificationService.updatePreferences(userId, preferences);

      res.status(200).json({
        success: true,
        message: "Notification preferences updated successfully",
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 9. Admin/system: create a new notification
  // -------------------------------
  createNotification: async (req, res, next) => {
    try {
      const { userId, type, title, message } = req.body;

      const notification = await NotificationService.createNotification({
        userId,
        type,
        title,
        message,
      });

      res.status(201).json({
        success: true,
        message: "Notification created successfully",
        data: { notification },
      });
    } catch (err) {
      next(err);
    }
  },
};

export default NotificationController;
