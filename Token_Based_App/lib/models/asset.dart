// ============================================
// FILE: models/asset.dart
// ========================================
import 'package:flutter/material.dart';

// --- AssetType and AssetStatus are kept as provided ---

enum AssetType {
  land('land'),
  livestock('livestock'),
  produce('produce'),
  vehicle('vehicle'),
  other('other');

  final String value;
  const AssetType(this.value);

  static AssetType fromString(String value) {
    return AssetType.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => AssetType.other,
    );
  }

  String get displayName {
    switch (this) {
      case AssetType.land:
        return 'Land';
      case AssetType.livestock:
        return 'Livestock';
      case AssetType.produce:
        return 'Produce';
      case AssetType.vehicle:
        return 'Vehicle';
      case AssetType.other:
        return 'Other';
    }
  }
}

enum AssetStatus {
  pending('pending'),
  approved('approved'),
  tokenized('tokenized'),
  rejected('rejected');

  final String value;
  const AssetStatus(this.value);

  static AssetStatus fromString(String value) {
    return AssetStatus.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => AssetStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case AssetStatus.pending:
        return 'Pending Review';
      case AssetStatus.approved:
        return 'Approved';
      case AssetStatus.tokenized:
        return 'Tokenized';
      case AssetStatus.rejected:
        return 'Rejected';
    }
  }
}

// --- Asset Class Updated with 'images' ---

class Asset {
  final int? id;
  final int ownerId;
  final String title;
  final String? description;
  final AssetType type;
  final double? valuation;
  final AssetStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String>? images; // FIX: Added missing 'images' property

  Asset({
    this.id,
    required this.ownerId,
    required this.title,
    this.description,
    required this.type,
    this.valuation,
    this.status = AssetStatus.pending,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.images, // FIX: Added to constructor
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      id: json['id'] as int?,
      ownerId: json['ownerId'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      type: AssetType.fromString(json['type'] as String),
      valuation: json['valuation'] != null
          ? double.parse(json['valuation'].toString())
          : null,
      status: AssetStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      // FIX: Handle JSON deserialization for images (assuming List<String>)
      images: (json['images'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'title': title,
      'description': description,
      'type': type.value,
      'valuation': valuation,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (images != null) 'images': images, // FIX: Added to JSON serialization
    };
  }

  Asset copyWith({
    int? id,
    int? ownerId,
    String? title,
    String? description,
    AssetType? type,
    double? valuation,
    AssetStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? images, // FIX: Added to copyWith
  }) {
    return Asset(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      valuation: valuation ?? this.valuation,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      images: images ?? this.images, // FIX: Added images update
    );
  }

  bool get isApproved => status == AssetStatus.approved;
  bool get isTokenized => status == AssetStatus.tokenized;
  bool get isPending => status == AssetStatus.pending;
  bool get isRejected => status == AssetStatus.rejected;
}
