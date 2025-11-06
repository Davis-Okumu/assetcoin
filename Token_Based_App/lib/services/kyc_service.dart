// ============================================
// FILE: services/kyc_service.dart
// ============================================

import 'api_service.dart';

class KycService {
  // Submit KYC documents
  static Future<Map<String, dynamic>> submitKyc({
    required String nationalId,
    required String idDocumentUrl,
  }) async {
    final response = await ApiService.post('/kyc/submit', {
      'nationalId': nationalId,
      'idDocumentUrl': idDocumentUrl,
    });
    return response;
  }

  // Get KYC status
  static Future<String> getKycStatus() async {
    final response = await ApiService.get('/kyc/status');
    return response['status'] ?? 'pending';
  }

  // Get KYC history
  static Future<List<Map<String, dynamic>>> getKycHistory() async {
    final response = await ApiService.get('/kyc/history');
    return List<Map<String, dynamic>>.from(response['logs'] ?? []);
  }

  // Update KYC documents
  static Future<Map<String, dynamic>> updateKycDocuments(
    String idDocumentUrl,
  ) async {
    final response = await ApiService.put('/kyc/update', {
      'idDocumentUrl': idDocumentUrl,
    });
    return response;
  }

  // Admin: Get pending KYC requests
  static Future<List<Map<String, dynamic>>> getPendingKycRequests() async {
    final response = await ApiService.get('/kyc/pending');
    return List<Map<String, dynamic>>.from(response['requests'] ?? []);
  }

  // Admin: Approve KYC
  static Future<void> approveKyc({required int userId, String? remarks}) async {
    await ApiService.post('/kyc/approve', {
      'userId': userId,
      'remarks': remarks,
    });
  }

  // Admin: Reject KYC
  static Future<void> rejectKyc({
    required int userId,
    required String remarks,
  }) async {
    await ApiService.post('/kyc/reject', {
      'userId': userId,
      'remarks': remarks,
    });
  }
}
