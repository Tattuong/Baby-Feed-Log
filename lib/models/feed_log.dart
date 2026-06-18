import 'package:flutter/material.dart';

enum FeedLogType { feed, sleep, diaper, weight }

extension FeedLogTypeX on FeedLogType {
  String get nameKey => switch (this) {
        FeedLogType.feed => 'logTypeFeed',
        FeedLogType.sleep => 'logTypeSleep',
        FeedLogType.diaper => 'logTypeDiaper',
        FeedLogType.weight => 'logTypeWeight',
      };

  IconData get icon => switch (this) {
        FeedLogType.feed => Icons.local_drink_rounded,
        FeedLogType.sleep => Icons.bedtime_rounded,
        FeedLogType.diaper => Icons.baby_changing_station_rounded,
        FeedLogType.weight => Icons.monitor_weight_rounded,
      };

  Color get color => switch (this) {
        FeedLogType.feed => const Color(0xFFFB7185),
        FeedLogType.sleep => const Color(0xFF818CF8),
        FeedLogType.diaper => const Color(0xFF34D399),
        FeedLogType.weight => const Color(0xFFFBBF24),
      };
}

enum FeedSide { left, right, bottle }

enum DiaperType { wet, dirty, both }

class FeedLog {
  final String id;
  final FeedLogType type;
  final DateTime timestamp;
  final String babyId;
  final int? amountMl;
  final FeedSide? feedSide;
  final DateTime? sleepEnd;
  final DiaperType? diaperType;
  final double? weightKg;
  final String? notes;

  const FeedLog({
    required this.id,
    required this.type,
    required this.timestamp,
    required this.babyId,
    this.amountMl,
    this.feedSide,
    this.sleepEnd,
    this.diaperType,
    this.weightKg,
    this.notes,
  });

  Duration? get sleepDuration {
    if (type != FeedLogType.sleep || sleepEnd == null) return null;
    return sleepEnd!.difference(timestamp);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'timestamp': timestamp.toIso8601String(),
        'babyId': babyId,
        if (amountMl != null) 'amountMl': amountMl,
        if (feedSide != null) 'feedSide': feedSide!.index,
        if (sleepEnd != null) 'sleepEnd': sleepEnd!.toIso8601String(),
        if (diaperType != null) 'diaperType': diaperType!.index,
        if (weightKg != null) 'weightKg': weightKg,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };

  factory FeedLog.fromJson(Map<String, dynamic> json) => FeedLog(
        id: json['id'] as String,
        type: FeedLogType.values[json['type'] as int],
        timestamp: DateTime.parse(json['timestamp'] as String),
        babyId: json['babyId'] as String? ?? 'default',
        amountMl: json['amountMl'] as int?,
        feedSide: json['feedSide'] != null ? FeedSide.values[json['feedSide'] as int] : null,
        sleepEnd: json['sleepEnd'] != null ? DateTime.parse(json['sleepEnd'] as String) : null,
        diaperType: json['diaperType'] != null ? DiaperType.values[json['diaperType'] as int] : null,
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        notes: json['notes'] as String?,
      );

  FeedLog copyWith({
    DateTime? timestamp,
    int? amountMl,
    FeedSide? feedSide,
    DateTime? sleepEnd,
    DiaperType? diaperType,
    double? weightKg,
    String? notes,
  }) =>
      FeedLog(
        id: id,
        type: type,
        timestamp: timestamp ?? this.timestamp,
        babyId: babyId,
        amountMl: amountMl ?? this.amountMl,
        feedSide: feedSide ?? this.feedSide,
        sleepEnd: sleepEnd ?? this.sleepEnd,
        diaperType: diaperType ?? this.diaperType,
        weightKg: weightKg ?? this.weightKg,
        notes: notes ?? this.notes,
      );
}

class BabyProfile {
  final String id;
  final String name;
  final DateTime? birthDate;

  const BabyProfile({required this.id, required this.name, this.birthDate});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (birthDate != null) 'birthDate': birthDate!.toIso8601String(),
      };

  factory BabyProfile.fromJson(Map<String, dynamic> json) => BabyProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        birthDate: json['birthDate'] != null ? DateTime.parse(json['birthDate'] as String) : null,
      );

  BabyProfile copyWith({String? name, DateTime? birthDate}) => BabyProfile(
        id: id,
        name: name ?? this.name,
        birthDate: birthDate ?? this.birthDate,
      );
}
