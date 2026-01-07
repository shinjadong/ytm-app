import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/track.dart';

// Completed tracks state
class TracksNotifier extends StateNotifier<List<Track>> {
  final Box<Track> _box;

  TracksNotifier(this._box) : super([]) {
    _loadTracks();
  }

  void _loadTracks() {
    state = _box.values.toList()
      ..sort((a, b) => b.id.compareTo(a.id)); // Most recent first
  }

  Future<void> addTrack(Track track) async {
    await _box.put(track.id, track);
    _loadTracks();
  }

  Future<void> updateTrack(Track track) async {
    await _box.put(track.id, track);
    _loadTracks();
  }

  Future<void> removeTrack(String trackId) async {
    await _box.delete(trackId);
    _loadTracks();
  }

  Future<void> clearAll() async {
    await _box.clear();
    state = [];
  }

  Track? getTrack(String id) {
    try {
      return state.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Track> get completedTracks =>
      state.where((t) => t.status == DownloadStatus.completed).toList();
}

// Provider for the Hive box
final tracksBoxProvider = Provider<Box<Track>>((ref) {
  throw UnimplementedError('Must be overridden in main.dart');
});

// Provider for tracks notifier
final tracksProvider = StateNotifierProvider<TracksNotifier, List<Track>>((ref) {
  final box = ref.watch(tracksBoxProvider);
  return TracksNotifier(box);
});

// Provider for completed tracks only
final completedTracksProvider = Provider<List<Track>>((ref) {
  final tracks = ref.watch(tracksProvider);
  return tracks.where((t) => t.status == DownloadStatus.completed).toList();
});
