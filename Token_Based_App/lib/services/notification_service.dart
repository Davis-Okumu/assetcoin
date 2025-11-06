// ============================================
// FILE: services/notification_service.dart
// ============================================

import 'api_service.dart';

class NotificationService {
  // Get all notifications
  static Future<List<Map<String, dynamic>>> getNotifications() async {
    final response = await ApiService.get('/notifications');
    return List<Map<String, dynamic>>.from(response['notifications'] ?? []);
  }

  // Get new notifications
  static Future<List<Map<String, dynamic>>> getNewNotifications() async {
    final response = await ApiService.get('/notifications?status=new');
    return List<Map<String, dynamic>>.from(response['notifications'] ?? []);
  }

  // Get viewed notifications
  static Future<List<Map<String, dynamic>>> getViewedNotifications() async {
    final response = await ApiService.get('/notifications?status=viewed');
    return List<Map<String, dynamic>>.from(response['notifications'] ?? []);
  }

  // Get notifications by type
  static Future<List<Map<String, dynamic>>> getNotificationsByType(
    String type,
  ) async {
    final response = await ApiService.get('/notifications?type=$type');
    return List<Map<String, dynamic>>.from(response['notifications'] ?? []);
  }

  // Mark notification as viewed
  static Future<void> markAsViewed(int notificationId) async {
    await ApiService.patch('/notifications/$notificationId', {
      'status': 'viewed',
    });
  }

  // Mark all as viewed
  static Future<void> markAllAsViewed() async {
    await ApiService.patch('/notifications/mark-all-viewed', {});
  }

  // Delete notification
  static Future<void> deleteNotification(int notificationId) async {
    await ApiService.delete('/notifications/$notificationId');
  }

  // Get unread count
  static Future<int> getUnreadCount() async {
    final response = await ApiService.get('/notifications/unread-count');
    return response['count'] ?? 0;
  }

  // Update notification preferences
  static Future<void> updatePreferences({
    bool? emailNotifications,
    bool? smsNotifications,
    bool? inAppNotifications,
  }) async {
    await ApiService.put('/notifications/preferences', {
      if (emailNotifications != null) 'email': emailNotifications,
      if (smsNotifications != null) 'sms': smsNotifications,
      if (inAppNotifications != null) 'inApp': inAppNotifications,
    });
  }
}
