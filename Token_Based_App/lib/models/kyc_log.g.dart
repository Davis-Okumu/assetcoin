// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kyc_log.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KycLog _$KycLogFromJson(Map<String, dynamic> json) => KycLog(
  id: (json['id'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  idDocumentUrl: json['idDocumentUrl'] as String,
  remarks: json['remarks'] as String?,
  status:
      $enumDecodeNullable(_$KycStatusEnumMap, json['status']) ??
      KycStatus.pending,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$KycLogToJson(KycLog instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'idDocumentUrl': instance.idDocumentUrl,
  'remarks': instance.remarks,
  'status': _$KycStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$KycStatusEnumMap = {
  KycStatus.pending: 'pending',
  KycStatus.approved: 'approved',
  KycStatus.rejected: 'rejected',
};
