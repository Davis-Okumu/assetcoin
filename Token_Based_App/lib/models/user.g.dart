// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  id: (json['id'] as num).toInt(),
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  phone: json['phone'] as String,
  email: json['email'] as String?,
  nationalId: json['nationalId'] as String,
  idDocumentUrl: json['idDocumentUrl'] as String?,
  kycStatus:
      $enumDecodeNullable(_$KycStatusEnumMap, json['kycStatus']) ??
      KycStatus.pending,
  role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ?? UserRole.user,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'id': instance.id,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'phone': instance.phone,
  'email': instance.email,
  'nationalId': instance.nationalId,
  'idDocumentUrl': instance.idDocumentUrl,
  'kycStatus': _$KycStatusEnumMap[instance.kycStatus]!,
  'role': _$UserRoleEnumMap[instance.role]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$KycStatusEnumMap = {
  KycStatus.pending: 'pending',
  KycStatus.verified: 'verified',
  KycStatus.rejected: 'rejected',
};

const _$UserRoleEnumMap = {UserRole.user: 'user', UserRole.admin: 'admin'};
