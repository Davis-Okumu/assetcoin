// ============================================
// FILE: controllers/notification_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/notification_service.dart';

class NotificationController extends GetxController {
  // Observable variables
  final isLoading = false.obs;
  final notifications = <Map<String, dynamic>>[].obs;
  final newNotifications = <Map<String, dynamic>>[].obs;
  final viewedNotifications = <Map<String, dynamic>>[].obs;
  final unreadCount = 0.obs;
  final selectedType = 'all'.obs; // all, system, trading, wallet

  // Notification preferences
  final emailNotifications = true.obs;
  final smsNotifications = true.obs;
  final inAppNotifications = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
    fetchUnreadCount();
  }

  // Fetch all notifications
  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      final fetchedNotifications = await NotificationService.getNotifications();
      notifications.value = fetchedNotifications;

      // Separate new and viewed
      newNotifications.value = fetchedNotifications
          .where((n) => n['status'] == 'new')
          .toList();
      viewedNotifications.value = fetchedNotifications
          .where((n) => n['status'] == 'viewed')
          .toList();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch notifications: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get notifications by type
  Future<void> fetchNotificationsByType(String type) async {
    try {
      isLoading.value = true;
      selectedType.value = type;

      if (type == 'all') {
        await fetchNotifications();
      } else {
        final filtered = await NotificationService.getNotificationsByType(type);
        notifications.value = filtered;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch notifications: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Mark notification as viewed
  Future<void> markAsViewed(int notificationId) async {
    try {
      await NotificationService.markAsViewed(notificationId);

      // Update local state
      final index = notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        notifications[index]['status'] = 'viewed';

        // Move from new to viewed
        newNotifications.removeWhere((n) => n['id'] == notificationId);
        viewedNotifications.insert(0, notifications[index]);
      }

      // Update unread count
      unreadCount.value = unreadCount.value > 0 ? unreadCount.value - 1 : 0;
    } catch (e) {
      debugPrint('Error marking notification as viewed: $e');
    }
  }

  // Mark all as viewed
  Future<void> markAllAsViewed() async {
    try {
      await NotificationService.markAllAsViewed();

      // Update local state
      for (var notification in newNotifications) {
        notification['status'] = 'viewed';
        viewedNotifications.insert(0, notification);
      }

      newNotifications.clear();
      unreadCount.value = 0;

      Get.snackbar(
        'Success',
        'All notifications marked as read',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to mark all as read: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Delete notification
  Future<void> deleteNotification(int notificationId) async {
    try {
      await NotificationService.deleteNotification(notificationId);

      // Remove from local lists
      notifications.removeWhere((n) => n['id'] == notificationId);
      newNotifications.removeWhere((n) => n['id'] == notificationId);
      viewedNotifications.removeWhere((n) => n['id'] == notificationId);

      Get.snackbar(
        'Success',
        'Notification deleted',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete notification: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Fetch unread count
  Future<void> fetchUnreadCount() async {
    try {
      final count = await NotificationService.getUnreadCount();
      unreadCount.value = count;
    } catch (e) {
      debugPrint('Error fetching unread count: $e');
    }
  }

  // Update notification preferences
  Future<void> updatePreferences() async {
    try {
      await NotificationService.updatePreferences(
        emailNotifications: emailNotifications.value,
        smsNotifications: smsNotifications.value,
        inAppNotifications: inAppNotifications.value,
      );

      Get.snackbar(
        'Success',
        'Notification preferences updated',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update preferences: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Toggle notification type
  void toggleEmailNotifications(bool value) {
    emailNotifications.value = value;
  }

  void toggleSmsNotifications(bool value) {
    smsNotifications.value = value;
  }

  void toggleInAppNotifications(bool value) {
    inAppNotifications.value = value;
  }
}
