import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/iap_constants.dart';
import '../core/services/storage_service.dart';
import '../models/feed_log.dart';

class FeedProvider extends ChangeNotifier {
  static const _logsKey = 'bn_feed_logs';
  static const _babiesKey = 'bn_babies';
  static const _activeBabyKey = 'bn_active_baby';

  final _uuid = const Uuid();

  List<FeedLog> _logs = [];
  List<BabyProfile> _babies = [];
  String _activeBabyId = 'default';
  bool _loaded = false;

  List<FeedLog> get logs => List.unmodifiable(_logs);
  List<BabyProfile> get babies => List.unmodifiable(_babies);
  String get activeBabyId => _activeBabyId;
  bool get isLoaded => _loaded;

  BabyProfile get activeBaby =>
      _babies.firstWhere((b) => b.id == _activeBabyId, orElse: () => _babies.first);

  Future<void> load() async {
    final babiesRaw = await StorageService.instance.getString(_babiesKey);
    if (babiesRaw != null && babiesRaw.isNotEmpty) {
      _babies = StorageService.decodeList(babiesRaw).map((e) => BabyProfile.fromJson(e)).toList();
    }
    if (_babies.isEmpty) {
      _babies = [const BabyProfile(id: 'default', name: 'Baby')];
    }

    _activeBabyId = await StorageService.instance.getString(_activeBabyKey) ?? _babies.first.id;

    final raw = await StorageService.instance.getString(_logsKey);
    if (raw != null && raw.isNotEmpty) {
      _logs = StorageService.decodeList(raw).map((e) => FeedLog.fromJson(e)).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await StorageService.instance.saveString(_logsKey, StorageService.encodeList(_logs.map((l) => l.toJson()).toList()));
    await StorageService.instance.saveString(_babiesKey, StorageService.encodeList(_babies.map((b) => b.toJson()).toList()));
    await StorageService.instance.saveString(_activeBabyKey, _activeBabyId);
  }

  List<FeedLog> logsForBaby(String babyId, {bool unlimitedHistory = false}) {
    final filtered = _logs.where((l) => l.babyId == babyId).toList();
    if (unlimitedHistory) return filtered;
    final cutoff = DateTime.now().subtract(Duration(days: IapConstants.freeHistoryDays));
    return filtered.where((l) => l.timestamp.isAfter(cutoff)).toList();
  }

  List<FeedLog> todayLogs(String babyId) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return logsForBaby(babyId, unlimitedHistory: true)
        .where((l) => !l.timestamp.isBefore(start))
        .toList();
  }

  FeedLog? lastLog(String babyId, FeedLogType type) {
    for (final log in logsForBaby(babyId, unlimitedHistory: true)) {
      if (log.type == type) return log;
    }
    return null;
  }

  List<FeedLog> weightLogs(String babyId) =>
      logsForBaby(babyId, unlimitedHistory: true).where((l) => l.type == FeedLogType.weight).toList();

  Future<FeedLog> addLog(FeedLog log) async {
    _logs.insert(0, log);
    await _persist();
    notifyListeners();
    return log;
  }

  Future<void> deleteLog(String id) async {
    _logs.removeWhere((l) => l.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> updateLog(FeedLog log) async {
    final i = _logs.indexWhere((l) => l.id == log.id);
    if (i < 0) return;
    _logs[i] = log;
    _logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _persist();
    notifyListeners();
  }

  Future<bool> addBaby(String name, {required bool allowMulti}) async {
    if (name.trim().isEmpty) return false;
    if (!allowMulti && _babies.length >= IapConstants.freeBabyLimit) return false;
    final baby = BabyProfile(id: _uuid.v4(), name: name.trim());
    _babies.add(baby);
    _activeBabyId = baby.id;
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> setActiveBaby(String id) async {
    if (!_babies.any((b) => b.id == id)) return;
    _activeBabyId = id;
    await _persist();
    notifyListeners();
  }

  Future<void> updateBaby(BabyProfile baby) async {
    final i = _babies.indexWhere((b) => b.id == baby.id);
    if (i < 0) return;
    _babies[i] = baby;
    await _persist();
    notifyListeners();
  }

  String exportAll(String Function(String key) translate) {
    final buffer = StringBuffer();
    for (final baby in _babies) {
      buffer.writeln('=== ${baby.name} ===');
      final babyLogs = logsForBaby(baby.id, unlimitedHistory: true);
      for (final log in babyLogs.reversed) {
        buffer.writeln(_formatLog(log, translate));
      }
      buffer.writeln();
    }
    return buffer.toString().trim();
  }

  String exportToday(String Function(String key) translate, String babyId) {
    final buffer = StringBuffer();
    for (final log in todayLogs(babyId).reversed) {
      buffer.writeln(_formatLog(log, translate));
    }
    return buffer.toString().trim();
  }

  String _formatLog(FeedLog log, String Function(String key) translate) {
    final time = '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}';
    final date = '${log.timestamp.day}/${log.timestamp.month}/${log.timestamp.year}';
    final type = translate(log.type.nameKey);
    final details = switch (log.type) {
      FeedLogType.feed => log.amountMl != null ? '${log.amountMl} ml' : '',
      FeedLogType.sleep => log.sleepDuration != null ? _formatDuration(log.sleepDuration!) : '',
      FeedLogType.diaper => log.diaperType != null ? translate(log.diaperType!.nameKey) : '',
      FeedLogType.weight => log.weightKg != null ? '${log.weightKg} kg' : '',
    };
    return '$date $time — $type${details.isNotEmpty ? ': $details' : ''}${log.notes != null && log.notes!.isNotEmpty ? ' (${log.notes})' : ''}';
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}

extension DiaperTypeX on DiaperType {
  String get nameKey => switch (this) {
        DiaperType.wet => 'diaperWet',
        DiaperType.dirty => 'diaperDirty',
        DiaperType.both => 'diaperBoth',
      };
}

extension FeedSideX on FeedSide {
  String get nameKey => switch (this) {
        FeedSide.left => 'feedSideLeft',
        FeedSide.right => 'feedSideRight',
        FeedSide.bottle => 'feedSideBottle',
      };
}
