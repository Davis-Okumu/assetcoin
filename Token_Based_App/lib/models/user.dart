// lib/models/user.dart
import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

/// User model matching the database schema
/// Handles both camelCase (Flutter) and snake_case (backend) conversion
@JsonSerializable()
class User {
  final int id;

  @JsonKey(name: 'firstName')
  final String firstName;

  @JsonKey(name: 'lastName')
  final String lastName;

  @JsonKey(name: 'phone')
  final String phone;

  @JsonKey(name: 'email')
  final String? email;

  @JsonKey(name: 'nationalId')
  final String nationalId;

  @JsonKey(name: 'idDocumentUrl')
  final String? idDocumentUrl;

  // Password hash is never sent to frontend
  // Only used during registration
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? passwordHash;

  @JsonKey(name: 'kycStatus')
  final KycStatus kycStatus;

  @JsonKey(name: 'role')
  final UserRole role;

  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    required this.nationalId,
    this.idDocumentUrl,
    this.passwordHash,
    this.kycStatus = KycStatus.pending,
    this.role = UserRole.user,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create User from JSON (handles both camelCase and snake_case)
  factory User.fromJson(Map<String, dynamic> json) {
    // Handle flexible JSON keys from backend
    return User(
      id: json['id'] as int,
      firstName: json['firstName'] as String? ?? json['first_name'] as String,
      lastName: json['lastName'] as String? ?? json['last_name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      nationalId:
          json['nationalId'] as String? ?? json['national_id'] as String,
      idDocumentUrl:
          json['idDocumentUrl'] as String? ??
          json['id_document_url'] as String?,
      kycStatus: _parseKycStatus(json['kycStatus'] ?? json['kyc_status']),
      role: _parseUserRole(json['role']),
      createdAt: DateTime.parse(
        json['createdAt'] as String? ?? json['created_at'] as String,
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] as String? ?? json['updated_at'] as String,
      ),
    );
  }

  /// Convert User to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'nationalId': nationalId,
      'idDocumentUrl': idDocumentUrl,
      'kycStatus': kycStatus.value,
      'role': role.value,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Get full name
  String get fullName => '$firstName $lastName';

  /// Get initials for avatar
  String get initials => '${firstName[0]}${lastName[0]}'.toUpperCase();

  /// Check if user is admin
  bool get isAdmin => role == UserRole.admin;

  /// Check if user is regular user
  bool get isUser => role == UserRole.user;

  /// Check if KYC is verified
  bool get isKycVerified => kycStatus == KycStatus.verified;

  /// Check if KYC is pending
  bool get isKycPending => kycStatus == KycStatus.pending;

  /// Check if KYC is rejected
  bool get isKycRejected => kycStatus == KycStatus.rejected;

  /// Check if user has uploaded ID document
  bool get hasIdDocument => idDocumentUrl != null && idDocumentUrl!.isNotEmpty;

  /// Check if email is provided
  bool get hasEmail => email != null && email!.isNotEmpty;

  /// Get display phone number (format: +254 712 345 678)
  String get formattedPhone {
    if (phone.startsWith('+254')) {
      final digits = phone.substring(4);
      return '+254 ${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
    } else if (phone.startsWith('0')) {
      return '0${phone.substring(1, 4)} ${phone.substring(4, 7)} ${phone.substring(7)}';
    }
    return phone;
  }

  /// Get KYC status display text
  String get kycStatusText {
    switch (kycStatus) {
      case KycStatus.pending:
        return 'KYC Pending';
      case KycStatus.verified:
        return 'KYC Verified';
      case KycStatus.rejected:
        return 'KYC Rejected';
    }
  }

  /// Get KYC status color
  /// Returns color name as string for UI
  String get kycStatusColor {
    switch (kycStatus) {
      case KycStatus.pending:
        return 'orange';
      case KycStatus.verified:
        return 'green';
      case KycStatus.rejected:
        return 'red';
    }
  }

  /// Copy with method for immutability
  User copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    String? nationalId,
    String? idDocumentUrl,
    String? passwordHash,
    KycStatus? kycStatus,
    UserRole? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      nationalId: nationalId ?? this.nationalId,
      idDocumentUrl: idDocumentUrl ?? this.idDocumentUrl,
      passwordHash: passwordHash ?? this.passwordHash,
      kycStatus: kycStatus ?? this.kycStatus,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Parse KYC status from string
  static KycStatus _parseKycStatus(dynamic value) {
    if (value == null) return KycStatus.pending;
    final statusStr = value.toString().toLowerCase();
    switch (statusStr) {
      case 'verified':
        return KycStatus.verified;
      case 'rejected':
        return KycStatus.rejected;
      default:
        return KycStatus.pending;
    }
  }

  /// Parse user role from string
  static UserRole _parseUserRole(dynamic value) {
    if (value == null) return UserRole.user;
    final roleStr = value.toString().toLowerCase();
    return roleStr == 'admin' ? UserRole.admin : UserRole.user;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User(id: $id, name: $fullName, phone: $phone, kycStatus: ${kycStatus.value})';
  }
}

/// KYC Status Enum
/// Matches database: ENUM('pending','verified','rejected')
enum KycStatus {
  pending('pending'),
  verified('verified'),
  rejected('rejected');

  final String value;
  const KycStatus(this.value);

  /// Get enum from string value
  static KycStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'verified':
        return KycStatus.verified;
      case 'rejected':
        return KycStatus.rejected;
      default:
        return KycStatus.pending;
    }
  }
}

/// User Role Enum
/// Matches database: ENUM('user','admin')
enum UserRole {
  user('user'),
  admin('admin');

  final String value;
  const UserRole(this.value);

  /// Get enum from string value
  static UserRole fromString(String value) {
    return value.toLowerCase() == 'admin' ? UserRole.admin : UserRole.user;
  }
}

/// Extension methods for User lists
extension UserListExtension on List<User> {
  /// Get all verified users
  List<User> get verified => where((u) => u.isKycVerified).toList();

  /// Get all pending users
  List<User> get pending => where((u) => u.isKycPending).toList();

  /// Get all admins
  List<User> get admins => where((u) => u.isAdmin).toList();

  /// Get all regular users
  List<User> get regularUsers => where((u) => u.isUser).toList();

  /// Search users by name or email
  List<User> search(String query) {
    final lowerQuery = query.toLowerCase();
    return where(
      (user) =>
          user.fullName.toLowerCase().contains(lowerQuery) ||
          (user.email?.toLowerCase().contains(lowerQuery) ?? false) ||
          user.phone.contains(query),
    ).toList();
  }
}
