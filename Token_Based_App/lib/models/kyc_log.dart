// lib/models/kyc_log.dart
import 'package:json_annotation/json_annotation.dart';

part 'kyc_log.g.dart';

/// KYC Log model representing a KYC submission record
@JsonSerializable()
class KycLog {
  final int id;

  @JsonKey(name: 'userId')
  final int userId;

  @JsonKey(name: 'idDocumentUrl')
  final String idDocumentUrl;

  @JsonKey(name: 'remarks')
  final String? remarks;

  @JsonKey(name: 'status')
  final KycStatus status;

  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt;

  KycLog({
    required this.id,
    required this.userId,
    required this.idDocumentUrl,
    this.remarks,
    this.status = KycStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory method to create KycLog from JSON
  factory KycLog.fromJson(Map<String, dynamic> json) => _$KycLogFromJson(json);

  /// Convert KycLog to JSON
  Map<String, dynamic> toJson() => _$KycLogToJson(this);

  /// Check if log is pending
  bool get isPending => status == KycStatus.pending;

  /// Check if log is approved
  bool get isApproved => status == KycStatus.approved;

  /// Check if log is rejected
  bool get isRejected => status == KycStatus.rejected;

  @override
  String toString() {
    return 'KycLog(id: $id, userId: $userId, status: ${status.value})';
  }
}

/// KYC Status Enum
@JsonEnum()
enum KycStatus {
  @JsonValue('pending')
  pending('pending'),

  @JsonValue('approved')
  approved('approved'),

  @JsonValue('rejected')
  rejected('rejected');

  final String value;
  const KycStatus(this.value);

  /// Get enum from string
  static KycStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'approved':
        return KycStatus.approved;
      case 'rejected':
        return KycStatus.rejected;
      default:
        return KycStatus.pending;
    }
  }
}
