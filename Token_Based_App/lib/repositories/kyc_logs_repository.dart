// ========================================
// repositories/kyc_logs_repository.dart
// ========================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kyc_log.dart';
import '../models/api_response.dart';

class KycLogsRepository {
  final String baseUrl;
  final http.Client client;
  final String Function() getAuthToken;

  KycLogsRepository({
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

  /// Submit KYC log (create new submission)
  Future<ApiResponse<KycLog>> submitKycLog({
    required String idDocumentUrl,
    String? remarks,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/kyc/submit'),
        headers: _headers,
        body: jsonEncode({
          'idDocumentUrl': idDocumentUrl,
          if (remarks != null) 'remarks': remarks,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: KycLog.fromJson(data['data']),
          message: data['message'] ?? 'KYC submitted successfully',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to submit KYC',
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

  /// Get KYC log by ID
  Future<ApiResponse<KycLog>> getKycLogById(int logId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/kyc/logs/$logId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: KycLog.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'KYC log not found',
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

  /// Get user's KYC logs (their submission history)
  Future<ApiResponse<List<KycLog>>> getMyKycLogs({
    String? status, // 'pending', 'approved', 'rejected', or null for all
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/kyc/logs/my-submissions',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final logs = (data['data'] as List)
            .map((json) => KycLog.fromJson(json))
            .toList();
        return ApiResponse.success(data: logs);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch KYC logs',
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

  /// Get latest KYC log for current user
  Future<ApiResponse<KycLog>> getLatestKycLog() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/kyc/logs/latest'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: KycLog.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'No KYC submission found',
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

  /// Get current KYC status (simplified)
  Future<ApiResponse<Map<String, dynamic>>> getCurrentKycStatus() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/kyc/status'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: data['data']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch KYC status',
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

  // ========================================
  // ADMIN FUNCTIONS
  // ========================================

  /// Get all KYC logs (Admin only)
  Future<ApiResponse<List<KycLog>>> getAllKycLogs({
    String? status,
    int? userId,
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (userId != null) queryParams['userId'] = userId.toString();
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/admin/kyc/logs',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final logs = (data['data'] as List)
            .map((json) => KycLog.fromJson(json))
            .toList();
        return ApiResponse.success(data: logs);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch KYC logs',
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

  /// Get pending KYC submissions (Admin only)
  Future<ApiResponse<List<KycLog>>> getPendingSubmissions({
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/admin/kyc/pending',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final logs = (data['data'] as List)
            .map((json) => KycLog.fromJson(json))
            .toList();
        return ApiResponse.success(data: logs);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch pending submissions',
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

  /// Approve KYC submission (Admin only)
  Future<ApiResponse<KycLog>> approveKyc({
    required int logId,
    String? remarks,
  }) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/admin/kyc/logs/$logId/approve'),
        headers: _headers,
        body: jsonEncode({if (remarks != null) 'remarks': remarks}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: KycLog.fromJson(data['data']),
          message: data['message'] ?? 'KYC approved successfully',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to approve KYC',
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

  /// Reject KYC submission (Admin only)
  Future<ApiResponse<KycLog>> rejectKyc({
    required int logId,
    required String remarks,
  }) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/admin/kyc/logs/$logId/reject'),
        headers: _headers,
        body: jsonEncode({'remarks': remarks}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: KycLog.fromJson(data['data']),
          message: data['message'] ?? 'KYC rejected',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to reject KYC',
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

  /// Update KYC log status (Admin only)
  Future<ApiResponse<KycLog>> updateKycStatus({
    required int logId,
    required String status, // 'pending', 'approved', 'rejected'
    String? remarks,
  }) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/admin/kyc/logs/$logId/status'),
        headers: _headers,
        body: jsonEncode({
          'status': status,
          if (remarks != null) 'remarks': remarks,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: KycLog.fromJson(data['data']),
          message: data['message'] ?? 'KYC status updated',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to update KYC status',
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

  /// Get KYC statistics (Admin only)
  Future<ApiResponse<Map<String, dynamic>>> getKycStatistics() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/admin/kyc/statistics'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: data['data'],
          message: data['message'] ?? 'Statistics retrieved',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch statistics',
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

  /// Get KYC logs by user ID (Admin only)
  Future<ApiResponse<List<KycLog>>> getKycLogsByUserId({
    required int userId,
    String? status,
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/admin/kyc/users/$userId/logs',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final logs = (data['data'] as List)
            .map((json) => KycLog.fromJson(json))
            .toList();
        return ApiResponse.success(data: logs);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch user KYC logs',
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

  /// Get average verification time (Admin only)
  Future<ApiResponse<Map<String, dynamic>>> getAverageVerificationTime() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/admin/kyc/verification-time'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: data['data']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch verification time',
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

  /// Delete KYC log (Admin only)
  Future<ApiResponse<void>> deleteKycLog(int logId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/admin/kyc/logs/$logId'),
        headers: _headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};
        return ApiResponse.success(
          message: data['message'] ?? 'KYC log deleted',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to delete KYC log',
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
