import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Settings state
class SettingsState {
  final int audioQuality; // 128, 256, 320
  final String downloadPath;
  final bool isPro;
  final bool downloadOverWifiOnly;
  final bool showNotifications;

  const SettingsState({
    this.audioQuality = 320,
    this.downloadPath = '/Music/YTM',
    this.isPro = false,
    this.downloadOverWifiOnly = false,
    this.showNotifications = true,
  });

  SettingsState copyWith({
    int? audioQuality,
    String? downloadPath,
    bool? isPro,
    bool? downloadOverWifiOnly,
    bool? showNotifications,
  }) {
    return SettingsState(
      audioQuality: audioQuality ?? this.audioQuality,
      downloadPath: downloadPath ?? this.downloadPath,
      isPro: isPro ?? this.isPro,
      downloadOverWifiOnly: downloadOverWifiOnly ?? this.downloadOverWifiOnly,
      showNotifications: showNotifications ?? this.showNotifications,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'audioQuality': audioQuality,
      'downloadPath': downloadPath,
      'isPro': isPro,
      'downloadOverWifiOnly': downloadOverWifiOnly,
      'showNotifications': showNotifications,
    };
  }

  factory SettingsState.fromMap(Map<dynamic, dynamic> map) {
    return SettingsState(
      audioQuality: map['audioQuality'] ?? 320,
      downloadPath: map['downloadPath'] ?? '/Music/YTM',
      isPro: map['isPro'] ?? false,
      downloadOverWifiOnly: map['downloadOverWifiOnly'] ?? false,
      showNotifications: map['showNotifications'] ?? true,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final Box _box;

  SettingsNotifier(this._box) : super(const SettingsState()) {
    _loadSettings();
  }

  void _loadSettings() {
    final data = _box.get('settings');
    if (data != null) {
      state = SettingsState.fromMap(Map<dynamic, dynamic>.from(data));
    }
  }

  Future<void> _saveSettings() async {
    await _box.put('settings', state.toMap());
  }

  Future<void> setAudioQuality(int quality) async {
    state = state.copyWith(audioQuality: quality);
    await _saveSettings();
  }

  Future<void> setDownloadPath(String path) async {
    state = state.copyWith(downloadPath: path);
    await _saveSettings();
  }

  Future<void> setPro(bool isPro) async {
    state = state.copyWith(isPro: isPro);
    await _saveSettings();
  }

  Future<void> setDownloadOverWifiOnly(bool value) async {
    state = state.copyWith(downloadOverWifiOnly: value);
    await _saveSettings();
  }

  Future<void> setShowNotifications(bool value) async {
    state = state.copyWith(showNotifications: value);
    await _saveSettings();
  }

  Future<void> resetSettings() async {
    state = const SettingsState();
    await _saveSettings();
  }
}

// Provider for settings box
final settingsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('Must be overridden in main.dart');
});

// Provider for settings
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return SettingsNotifier(box);
});

// Convenience providers
final audioQualityProvider = Provider<int>((ref) {
  return ref.watch(settingsProvider).audioQuality;
});

final isProProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).isPro;
});
