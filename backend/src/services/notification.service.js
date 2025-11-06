// src/services/notification.service.js

import notificationRepo from "../repositories/notification.repo.js";
import userRepo from "../repositories/user.repo.js";

/**
 * Predefined notification messages
 * Centralized to ensure consistency across the app
 */
export const NOTIFICATION_MESSAGES = {
  SYSTEM: {
    WELCOME: "Welcome to AssetCoin! Unlock the value of your assets securely.",
    KYC_APPROVED: "Your KYC has been approved.",
    KYC_REJECTED: "Your KYC has been rejected. Please check the remarks.",
    ACCOUNT_DEACTIVATED: "Your account has been deactivated.",
  },
  TRADING: {
    TOKEN_PURCHASED: "You successfully purchased tokens.",
    TOKEN_SOLD: "You successfully sold tokens.",
    ASSET_TOKENIZED: "Your asset has been tokenized and is available in the marketplace.",
  },
  WALLET: {
    DEPOSIT: "Your deposit was successful.",
    WITHDRAWAL: "Your withdrawal was successful.",
    BALANCE_UPDATE: "Your wallet balance has been updated.",
  },
};

export default class NotificationService {
  /**
   * Create a new notification for a user
   * @param {Object} params
   * @param {number} params.userId
   * @param {'system'|'trading'|'wallet'} params.type
   * @param {string} params.message
   */
  async createNotification({ userId, type, message }) {
    // Validate user exists
    const user = await userRepo.findById(userId);
    if (!user) {
      throw new Error("User not found");
    }

    // Save notification
    return await notificationRepo.createNotification({
      userId,
      type,
      message,
      status: "new",
    });
  }

  /**
   * Send a predefined notification by type/key
   * @param {number} userId
   * @param {'SYSTEM'|'TRADING'|'WALLET'} category
   * @param {string} key - Message key inside category
   */
  async sendPredefined(userId, category, key) {
    const message = NOTIFICATION_MESSAGES[category]?.[key];
    if (!message) {
      throw new Error(`Notification message not found for ${category}.${key}`);
    }
    return this.createNotification({ userId, type: category.toLowerCase(), message });
  }

  /**
   * Get notifications for a user with optional filters
   * @param {number} userId
   * @param {Object} filters
   * @param {'new'|'viewed'} filters.status
   * @param {'system'|'trading'|'wallet'} filters.type
   */
  async getUserNotifications(userId, filters = {}) {
    return await notificationRepo.findByUser(userId, filters);
  }

  /**
   * Mark a notification as viewed
   * @param {number} notificationId
   */
  async markAsViewed(notificationId) {
    const notification = await notificationRepo.findById(notificationId);
    if (!notification) {
      throw new Error("Notification not found");
    }

    return await notificationRepo.updateNotification(notificationId, {
      status: "viewed",
    });
  }

  /**
   * Mark all notifications for a user as viewed
   * @param {number} userId
   */
  async markAllAsViewed(userId) {
    return await notificationRepo.updateAllByUser(userId, { status: "viewed" });
  }
}
