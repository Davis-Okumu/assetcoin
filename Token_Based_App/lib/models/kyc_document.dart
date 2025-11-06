// ============================================
// FILE: models/kyc_documnent.dart
// ========================================
class KycDocument {
  final int? id;
  final int userId;
  final DateTime submittedAt;
  final DateTime? verifiedAt;
  final KycStatus status;
  final String? remarks;
  final String? idDocumentUrl;

  KycDocument({
    this.id,
    required this.userId,
    DateTime? submittedAt,
    this.verifiedAt,
    this.status = KycStatus.pending,
    this.remarks,
    this.idDocumentUrl,
  }) : submittedAt = submittedAt ?? DateTime.now();

  factory KycDocument.fromJson(Map<String, dynamic> json) {
    return KycDocument(
      id: json['id'] as int?,
      userId: json['userId'] as int,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'] as String)
          : null,
      status: KycStatus.fromString(json['status'] as String),
      remarks: json['remarks'] as String?,
      idDocumentUrl: json['idDocumentUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'submittedAt': submittedAt.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'status': status.value,
      'remarks': remarks,
      'idDocumentUrl': idDocumentUrl,
    };
  }

  KycDocument copyWith({
    int? id,
    int? userId,
    DateTime? submittedAt,
    DateTime? verifiedAt,
    KycStatus? status,
    String? remarks,
    String? idDocumentUrl,
  }) {
    return KycDocument(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      submittedAt: submittedAt ?? this.submittedAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
      idDocumentUrl: idDocumentUrl ?? this.idDocumentUrl,
    );
  }

  KycDocument approve({String? remarks}) {
    return copyWith(
      status: KycStatus.approved,
      verifiedAt: DateTime.now(),
      remarks: remarks,
    );
  }

  KycDocument reject({required String remarks}) {
    return copyWith(
      status: KycStatus.rejected,
      verifiedAt: DateTime.now(),
      remarks: remarks,
    );
  }

  bool get isPending => status == KycStatus.pending;
  bool get isApproved => status == KycStatus.approved;
  bool get isRejected => status == KycStatus.rejected;

  Duration? get processingTime {
    if (verifiedAt == null) return null;
    return verifiedAt!.difference(submittedAt);
  }

  String get formattedProcessingTime {
    final time = processingTime;
    if (time == null) return 'In progress';

    if (time.inHours < 1) {
      return '${time.inMinutes} minutes';
    } else if (time.inDays < 1) {
      return '${time.inHours} hours';
    } else {
      return '${time.inDays} days';
    }
  }
}

enum KycStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  final String value;
  const KycStatus(this.value);

  static KycStatus fromString(String value) {
    return KycStatus.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => KycStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case KycStatus.pending:
        return 'Pending Review';
      case KycStatus.approved:
        return 'Verified';
      case KycStatus.rejected:
        return 'Rejected';
    }
  }

  String get statusColor {
    switch (this) {
      case KycStatus.pending:
        return '#FFA500';
      case KycStatus.approved:
        return '#4CAF50';
      case KycStatus.rejected:
        return '#F44336';
    }
  }
}

enum UserRole {
  user('user'),
  admin('admin');

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => UserRole.user,
    );
  }
}

class User {
  final int? id;
  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final String nationalId;
  final String? idDocumentUrl;
  final KycStatus kycStatus;
  final UserRole role;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    required this.nationalId,
    this.idDocumentUrl,
    this.kycStatus = KycStatus.pending,
    this.role = UserRole.user,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();
}
