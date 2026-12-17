import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/queue_display_snapshot.dart';

/// Persists the last received [QueueDisplaySnapshot], stable client identity,
/// and paired Manager device so 1:N displays recover cleanly across restarts.
class DisplaySnapshotCache {
  static const Uuid _uuid = Uuid();
  static const String _snapshotKey = 'sunbeon_display_last_snapshot';
  static const String _deviceIdKey = 'sunbeon_display_manager_id';
  static const String _deviceNameKey = 'sunbeon_display_manager_name';
  static const String _clientIdKey = 'sunbeon_display_client_id';
  static const String _displayNameKey = 'sunbeon_display_client_name';
  static const String _counterFilterKey = 'sunbeon_display_counter_filter';
  static const String _storeTitleKey = 'sunbeon_display_store_title';
  static const String _announcementKey = 'sunbeon_display_announcement';
  static const String _darkModeKey = 'sunbeon_display_dark_mode';
  static const String _soundEnabledKey = 'sunbeon_display_sound_enabled';
  static const String _showCounterNameKey = 'sunbeon_display_show_counter_name';

  Future<String> getOrCreateClientId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_clientIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final generated = 'display_${_uuid.v4().substring(0, 8)}';
    await prefs.setString(_clientIdKey, generated);
    return generated;
  }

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
    String? displayName,
    String? counterFilterId,
    bool? isDarkMode,
    bool? soundEnabled,
    bool? showCounterName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (storeTitle != null) await prefs.setString(_storeTitleKey, storeTitle);
    if (announcement != null) {
      await prefs.setString(_announcementKey, announcement);
    }
    if (displayName != null) {
      await prefs.setString(_displayNameKey, displayName);
    }
    if (counterFilterId != null) {
      if (counterFilterId.isEmpty) {
        await prefs.remove(_counterFilterKey);
      } else {
        await prefs.setString(_counterFilterKey, counterFilterId);
      }
    }
    if (isDarkMode != null) await prefs.setBool(_darkModeKey, isDarkMode);
    if (soundEnabled != null) {
      await prefs.setBool(_soundEnabledKey, soundEnabled);
    }
    if (showCounterName != null) {
      await prefs.setBool(_showCounterNameKey, showCounterName);
    }
  }

  Future<
    ({
      String? storeTitle,
      String? announcement,
      String? displayName,
      String? counterFilterId,
      bool isDarkMode,
      bool soundEnabled,
      bool showCounterName,
    })
  >
  loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      storeTitle: prefs.getString(_storeTitleKey),
      announcement: prefs.getString(_announcementKey),
      displayName: prefs.getString(_displayNameKey),
      counterFilterId: prefs.getString(_counterFilterKey),
      isDarkMode: prefs.getBool(_darkModeKey) ?? false,
      soundEnabled: prefs.getBool(_soundEnabledKey) ?? true,
      showCounterName: prefs.getBool(_showCounterNameKey) ?? true,
    );
  }
}
