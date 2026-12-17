import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/queue_display_snapshot.dart';

/// Persists the last received [QueueDisplaySnapshot] and paired Manager device
/// so the display board recovers cleanly across restarts or brief disconnects.
class DisplaySnapshotCache {
  static const String _snapshotKey = 'sunbeon_display_last_snapshot';
  static const String _deviceIdKey = 'sunbeon_display_manager_id';
  static const String _deviceNameKey = 'sunbeon_display_manager_name';
  static const String _counterFilterKey = 'sunbeon_display_counter_filter';
  static const String _storeTitleKey = 'sunbeon_display_store_title';
  static const String _announcementKey = 'sunbeon_display_announcement';
  static const String _darkModeKey = 'sunbeon_display_dark_mode';

  Future<void> saveSnapshot(QueueDisplaySnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_snapshotKey, jsonEncode(snapshot.toJson()));
  }

  Future<QueueDisplaySnapshot?> loadSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_snapshotKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return QueueDisplaySnapshot.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveManagerDevice({
    required String id,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deviceIdKey, id);
    await prefs.setString(_deviceNameKey, name);
  }

  Future<({String id, String name})?> loadManagerDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_deviceIdKey);
    final name = prefs.getString(_deviceNameKey);
    if (id == null || id.isEmpty || name == null || name.isEmpty) return null;
    return (id: id, name: name);
  }

  Future<void> clearManagerDevice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_deviceIdKey);
    await prefs.remove(_deviceNameKey);
  }

  Future<void> saveSettings({
    String? storeTitle,
    String? announcement,
    String? counterFilterId,
    bool? isDarkMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (storeTitle != null) await prefs.setString(_storeTitleKey, storeTitle);
    if (announcement != null) {
      await prefs.setString(_announcementKey, announcement);
    }
    if (counterFilterId != null) {
      if (counterFilterId.isEmpty) {
        await prefs.remove(_counterFilterKey);
      } else {
        await prefs.setString(_counterFilterKey, counterFilterId);
      }
    }
    if (isDarkMode != null) await prefs.setBool(_darkModeKey, isDarkMode);
  }

  Future<
    ({
      String? storeTitle,
      String? announcement,
      String? counterFilterId,
      bool isDarkMode,
    })
  >
  loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      storeTitle: prefs.getString(_storeTitleKey),
      announcement: prefs.getString(_announcementKey),
      counterFilterId: prefs.getString(_counterFilterKey),
      isDarkMode: prefs.getBool(_darkModeKey) ?? true,
    );
  }
}
