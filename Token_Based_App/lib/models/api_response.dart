/// Standard API response wrapper for all backend communications
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final ApiError? error;
  final Map<String, dynamic>? metadata;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
    this.metadata,
  });

  factory ApiResponse.success({
    T? data,
    String? message,
    Map<String, dynamic>? metadata,
  }) {
    return ApiResponse(
      success: true,
      data: data,
      message: message ?? 'Operation successful',
      metadata: metadata,
    );
  }

  factory ApiResponse.failure({
    required String message,
    ApiError? error,
    Map<String, dynamic>? metadata,
  }) {
    return ApiResponse(
      success: false,
      message: message,
      error: error,
      metadata: metadata,
    );
  }

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      error: json['error'] != null
          ? ApiError.fromJson(json['error'] as Map<String, dynamic>)
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'error': error?.toJson(),
      'metadata': metadata,
    };
  }

  bool get hasData => data != null;
  bool get hasError => error != null;
  bool get isSuccess => success && !hasError;
  bool get isFailure => !success || hasError;

  @override
  String toString() => 'ApiResponse(success: $success, message: $message)';
}

/// API Error details
class ApiError {
  final String code;
  final String message;
  final Map<String, dynamic>? details;
  final List<FieldError>? fieldErrors;
  final int? statusCode;

  ApiError({
    required this.code,
    required this.message,
    this.details,
    this.fieldErrors,
    this.statusCode,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'] as String,
      message: json['message'] as String,
      details: json['details'] as Map<String, dynamic>?,
      fieldErrors: json['fieldErrors'] != null
          ? (json['fieldErrors'] as List<dynamic>)
                .map((e) => FieldError.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
      statusCode: json['statusCode'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'details': details,
      'fieldErrors': fieldErrors?.map((e) => e.toJson()).toList(),
      'statusCode': statusCode,
    };
  }

  bool get hasFieldErrors => fieldErrors != null && fieldErrors!.isNotEmpty;

  String? getFieldError(String fieldName) {
    if (fieldErrors == null) return null;
    try {
      return fieldErrors!
          .firstWhere((error) => error.field == fieldName)
          .message;
    } catch (e) {
      return null;
    }
  }

  @override
  String toString() => 'ApiError(code: $code, message: $message)';
}

/// Field-level validation error
class FieldError {
  final String field;
  final String message;
  final String? code;

  FieldError({required this.field, required this.message, this.code});

  factory FieldError.fromJson(Map<String, dynamic> json) {
    return FieldError(
      field: json['field'] as String,
      message: json['message'] as String,
      code: json['code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'field': field, 'message': message, 'code': code};
  }

  @override
  String toString() => 'FieldError(field: $field, message: $message)';
}

/// Paginated response wrapper
class PaginatedResponse<T> {
  final List<T> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPreviousPage;

  PaginatedResponse({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  }) : hasNextPage = currentPage < totalPages,
       hasPreviousPage = currentPage > 1;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return PaginatedResponse(
      items: (json['items'] as List<dynamic>).map((e) => fromJsonT(e)).toList(),
      currentPage: json['currentPage'] as int,
      totalPages: json['totalPages'] as int,
      totalItems: json['totalItems'] as int,
      itemsPerPage: json['itemsPerPage'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'totalItems': totalItems,
      'itemsPerPage': itemsPerPage,
      'hasNextPage': hasNextPage,
      'hasPreviousPage': hasPreviousPage,
    };
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  bool get isFirstPage => currentPage == 1;
  bool get isLastPage => currentPage == totalPages;

  int get startIndex => (currentPage - 1) * itemsPerPage + 1;
  int get endIndex => startIndex + items.length - 1;

  String get pageInfo => 'Showing $startIndex-$endIndex of $totalItems';

  @override
  String toString() =>
      'PaginatedResponse(page: $currentPage/$totalPages, items: ${items.length})';
}

/// Authentication response
class AuthResponse {
  final String token;
  final String refreshToken;
  final UserProfile user;
  final DateTime expiresAt;

  AuthResponse({
    required this.token,
    required this.refreshToken,
    required this.user,
    required this.expiresAt,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      refreshToken: json['refreshToken'] as String,
      user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'refreshToken': refreshToken,
      'user': user.toJson(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Duration get timeUntilExpiry => expiresAt.difference(DateTime.now());

  bool get willExpireSoon => timeUntilExpiry.inMinutes < 5;
}

/// User profile for authentication responses
class UserProfile {
  final int id;
  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final String kycStatus;
  final String role;

  UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    required this.kycStatus,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      kycStatus: json['kycStatus'] as String,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'kycStatus': kycStatus,
      'role': role,
    };
  }

  String get fullName => '$firstName $lastName';

  bool get isKycVerified =>
      kycStatus.toLowerCase() == 'verified' ||
      kycStatus.toLowerCase() == 'approved';

  bool get isAdmin => role.toLowerCase() == 'admin';
}

/// Common API error codes
class ApiErrorCodes {
  // Authentication & Authorization
  static const String unauthorized = 'UNAUTHORIZED';
  static const String forbidden = 'FORBIDDEN';
  static const String invalidCredentials = 'INVALID_CREDENTIALS';
  static const String tokenExpired = 'TOKEN_EXPIRED';
  static const String accountDeactivated = 'ACCOUNT_DEACTIVATED';

  // Validation
  static const String validationError = 'VALIDATION_ERROR';
  static const String invalidInput = 'INVALID_INPUT';
  static const String missingRequiredField = 'MISSING_REQUIRED_FIELD';

  // Resource errors
  static const String notFound = 'NOT_FOUND';
  static const String duplicateEntry = 'DUPLICATE_ENTRY';
  static const String resourceConflict = 'RESOURCE_CONFLICT';

  // KYC related
  static const String kycRequired = 'KYC_REQUIRED';
  static const String kycPending = 'KYC_PENDING';
  static const String kycRejected = 'KYC_REJECTED';

  // Financial
  static const String insufficientBalance = 'INSUFFICIENT_BALANCE';
  static const String paymentFailed = 'PAYMENT_FAILED';
  static const String transactionFailed = 'TRANSACTION_FAILED';

  // Asset & Token related
  static const String assetNotApproved = 'ASSET_NOT_APPROVED';
  static const String assetNotFound = 'ASSET_NOT_FOUND';
  static const String tokenNotFound = 'TOKEN_NOT_FOUND';
  static const String insufficientTokens = 'INSUFFICIENT_TOKENS';

  // Trading
  static const String tradeNotAvailable = 'TRADE_NOT_AVAILABLE';
  static const String tradeExpired = 'TRADE_EXPIRED';
  static const String tradeCancelled = 'TRADE_CANCELLED';
  static const String invalidTradeAmount = 'INVALID_TRADE_AMOUNT';

  // System errors
  static const String serverError = 'SERVER_ERROR';
  static const String networkError = 'NETWORK_ERROR';
  static const String timeout = 'TIMEOUT';
  static const String serviceUnavailable = 'SERVICE_UNAVAILABLE';
  static const String maintenanceMode = 'MAINTENANCE_MODE';
}

/// API request helper for building query parameters
class ApiQueryParams {
  final Map<String, dynamic> _params = {};

  ApiQueryParams add(String key, dynamic value) {
    if (value != null) {
      _params[key] = value;
    }
    return this;
  }

  ApiQueryParams addAll(Map<String, dynamic> params) {
    params.forEach((key, value) {
      if (value != null) {
        _params[key] = value;
      }
    });
    return this;
  }

  ApiQueryParams addIfNotNull(String key, dynamic value) {
    if (value != null) {
      _params[key] = value;
    }
    return this;
  }

  ApiQueryParams addPage(int page) {
    _params['page'] = page;
    return this;
  }

  ApiQueryParams addLimit(int limit) {
    _params['limit'] = limit;
    return this;
  }

  ApiQueryParams addSort(String field, {bool ascending = true}) {
    _params['sort'] = field;
    _params['order'] = ascending ? 'asc' : 'desc';
    return this;
  }

  ApiQueryParams addSearch(String query) {
    if (query.isNotEmpty) {
      _params['search'] = query;
    }
    return this;
  }

  ApiQueryParams addFilter(String key, dynamic value) {
    if (value != null) {
      _params['filter[$key]'] = value;
    }
    return this;
  }

  Map<String, String> build() {
    return _params.map((key, value) => MapEntry(key, value.toString()));
  }

  String toQueryString() {
    if (_params.isEmpty) return '';
    final pairs = _params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}',
        )
        .join('&');
    return '?$pairs';
  }

  void clear() {
    _params.clear();
  }

  bool get isEmpty => _params.isEmpty;
  bool get isNotEmpty => _params.isNotEmpty;
}

/// Response wrapper for list operations without pagination
class ListResponse<T> {
  final List<T> items;
  final int totalCount;
  final Map<String, dynamic>? metadata;

  ListResponse({required this.items, required this.totalCount, this.metadata});

  factory ListResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return ListResponse(
      items: (json['items'] as List<dynamic>).map((e) => fromJsonT(e)).toList(),
      totalCount: json['totalCount'] as int,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'items': items, 'totalCount': totalCount, 'metadata': metadata};
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
}

/// HTTP status codes for reference
class HttpStatus {
  static const int ok = 200;
  static const int created = 201;
  static const int accepted = 202;
  static const int noContent = 204;
  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int conflict = 409;
  static const int unprocessableEntity = 422;
  static const int tooManyRequests = 429;
  static const int internalServerError = 500;
  static const int serviceUnavailable = 503;
}
