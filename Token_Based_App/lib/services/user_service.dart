// ========================================
// services/user_service.dart
// ========================================

import '../repositories/user_repository.dart';
import '../models/user.dart';
import '../models/kyc_document.dart' as kyc;
import '../models/api_response.dart';

class UserService {
  final UserRepository _userRepository;

  UserService({required UserRepository userRepository})
    : _userRepository = userRepository;

  /// Register a new user
  Future<ApiResponse<Map<String, dynamic>>> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String nationalId,
    required String password,
  }) async {
    return await _userRepository.register(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      email: email,
      nationalId: nationalId,
      password: password,
    );
  }

  /// Login user
  Future<ApiResponse<Map<String, dynamic>>> login({
    required String identifier,
    required String password,
  }) async {
    return await _userRepository.login(
      identifier: identifier,
      password: password,
    );
  }

  /// Set authentication token
  void setAuthToken(String token) {
    _userRepository.setAuthToken(token);
  }

  /// Clear authentication token
  void clearAuthToken() {
    _userRepository.clearAuthToken();
  }

  /// Get current user profile
  Future<ApiResponse<User>> getCurrentUser() async {
    final ApiResponse<dynamic> response = await _userRepository
        .getCurrentUser();
    return ApiResponse<User>(
      success: response.success,
      data: response.data as User?,
      message: response.message,
      error: response.error,
    );
  }

  /// Get user by ID
  Future<ApiResponse<User>> getUserById(int userId) async {
    final ApiResponse<dynamic> response = await _userRepository.getUserById(
      userId,
    );
    return ApiResponse<User>(
      success: response.success,
      data: response.data as User?,
      message: response.message,
      error: response.error,
    );
  }

  /// Update user profile
  Future<ApiResponse<User>> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
  }) async {
    final ApiResponse<dynamic> response = await _userRepository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
    );
    return ApiResponse<User>(
      success: response.success,
      data: response.data as User?,
      message: response.message,
      error: response.error,
    );
  }

  /// Change password
  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return await _userRepository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  /// Submit KYC document
  Future<ApiResponse<kyc.KycDocument>> submitKyc({
    required String idDocumentUrl,
  }) async {
    return await _userRepository.submitKyc(idDocumentUrl: idDocumentUrl);
  }

  /// Get KYC status
  Future<ApiResponse<kyc.KycDocument>> getKycStatus() async {
    return await _userRepository.getKycStatus();
  }

  Future<ApiResponse<AuthResponse>> refreshToken(String refreshToken) async {
    return await _userRepository.refreshToken(refreshToken);
  }

  /// Request password reset
  Future<ApiResponse<void>> requestPasswordReset(String email) async {
    return await _userRepository.requestPasswordReset(email);
  }

  /// Deactivate account
  Future<ApiResponse<void>> deactivateAccount(String password) async {
    return await _userRepository.deactivateAccount(password);
  }

  /// Download account data
  Future<ApiResponse<Map<String, dynamic>>> downloadAccountData() async {
    return await _userRepository.downloadAccountData();
  }

  /// Logout
  Future<void> logout() async {
    await _userRepository.logout();
  }

  void dispose() {
    _userRepository.dispose();
  }
}
