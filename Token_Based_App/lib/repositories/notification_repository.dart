// ========================================
// repositories/notification_repository.dart
// ========================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/notification_model.dart';
import '../models/api_response.dart';

class NotificationRepository {
  final String baseUrl;
  final http.Client client;
  final String Function() getAuthToken;

  NotificationRepository({
    required this.baseUrl,
    required this.getAuthToken,
    http.Client? client,
  }) : client = client ?? http.Client();

  Map<String, String> get _headers {
    final token = getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Get all notifications
  Future<ApiResponse<List<NotificationModel>>> getNotifications({
    String? status, // 'new', 'viewed', or null for all
    String? type, // 'system', 'trading', 'wallet', or null for all
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (type != null) queryParams['type'] = type;
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/notifications',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final notifications = (data['data'] as List)
            .map((json) => NotificationModel.fromJson(json))
            .toList();
        return ApiResponse.success(data: notifications);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch notifications',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get unread notification count
  Future<ApiResponse<int>> getUnreadCount() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/notifications/unread-count'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: data['data']['count'] as int);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch count',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Mark notification as viewed
  Future<ApiResponse<void>> markAsViewed(int notificationId) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/notifications/$notificationId/viewed'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          message: data['message'] ?? 'Notification marked as viewed',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to update notification',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Mark all notifications as viewed
  Future<ApiResponse<void>> markAllAsViewed() async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/notifications/mark-all-viewed'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          message: data['message'] ?? 'All notifications marked as viewed',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to update notifications',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Delete notification
  Future<ApiResponse<void>> deleteNotification(int notificationId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/notifications/$notificationId'),
        headers: _headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};
        return ApiResponse.success(
          message: data['message'] ?? 'Notification deleted',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to delete notification',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Delete all notifications
  Future<ApiResponse<void>> deleteAllNotifications() async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/notifications'),
        headers: _headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};
        return ApiResponse.success(
          message: data['message'] ?? 'All notifications deleted',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to delete notifications',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  void dispose() {
    client.close();
  }
}
