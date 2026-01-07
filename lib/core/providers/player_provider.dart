import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/track.dart';
import '../services/audio_player_service.dart';

// Player state
class PlayerState {
  final Track? currentTrack;
  final List<Track> playlist;
  final int currentIndex;
  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final bool isShuffled;
  final RepeatMode repeatMode;
  final double volume;

  const PlayerState({
    this.currentTrack,
    this.playlist = const [],
    this.currentIndex = -1,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isPlaying = false,
    this.isShuffled = false,
    this.repeatMode = RepeatMode.off,
    this.volume = 1.0,
  });

  PlayerState copyWith({
    Track? currentTrack,
    List<Track>? playlist,
    int? currentIndex,
    Duration? position,
    Duration? duration,
    bool? isPlaying,
    bool? isShuffled,
    RepeatMode? repeatMode,
    double? volume,
    bool clearCurrentTrack = false,
  }) {
    return PlayerState(
      currentTrack: clearCurrentTrack ? null : (currentTrack ?? this.currentTrack),
      playlist: playlist ?? this.playlist,
      currentIndex: currentIndex ?? this.currentIndex,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      isShuffled: isShuffled ?? this.isShuffled,
      repeatMode: repeatMode ?? this.repeatMode,
      volume: volume ?? this.volume,
    );
  }

  bool get hasNext => currentIndex < playlist.length - 1;
  bool get hasPrevious => currentIndex > 0;

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }
}

enum RepeatMode { off, one, all }

class PlayerNotifier extends StateNotifier<PlayerState> {
  final AudioPlayerService _audioService;

  PlayerNotifier(this._audioService) : super(const PlayerState()) {
    _initListeners();
  }

  void _initListeners() {
    _audioService.positionStream.listen((position) {
      state = state.copyWith(position: position);
    });

    _audioService.durationStream.listen((duration) {
      if (duration != null) {
        state = state.copyWith(duration: duration);
      }
    });

    _audioService.playingStream.listen((isPlaying) {
      state = state.copyWith(isPlaying: isPlaying);
    });

    _audioService.playerCompleteStream.listen((_) {
      _onTrackComplete();
    });
  }

  Future<void> playTrack(Track track, {List<Track>? playlist}) async {
    if (track.localPath == null) return;

    final newPlaylist = playlist ?? [track];
    final index = newPlaylist.indexWhere((t) => t.id == track.id);

    state = state.copyWith(
      currentTrack: track,
      playlist: newPlaylist,
      currentIndex: index >= 0 ? index : 0,
    );

    await _audioService.play(track.localPath!);
  }

  Future<void> play() async {
    await _audioService.resume();
  }

  Future<void> pause() async {
    await _audioService.pause();
  }

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(Duration position) async {
    await _audioService.seek(position);
  }

  Future<void> seekToProgress(double progress) async {
    final position = Duration(
      milliseconds: (state.duration.inMilliseconds * progress).round(),
    );
    await seek(position);
  }

  Future<void> playNext() async {
    if (!state.hasNext) {
      if (state.repeatMode == RepeatMode.all && state.playlist.isNotEmpty) {
        await _playAtIndex(0);
      }
      return;
    }
    await _playAtIndex(state.currentIndex + 1);
  }

  Future<void> playPrevious() async {
    // If more than 3 seconds into track, restart it
    if (state.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    if (!state.hasPrevious) {
      if (state.repeatMode == RepeatMode.all && state.playlist.isNotEmpty) {
        await _playAtIndex(state.playlist.length - 1);
      }
      return;
    }
    await _playAtIndex(state.currentIndex - 1);
  }

  Future<void> _playAtIndex(int index) async {
    if (index < 0 || index >= state.playlist.length) return;

    final track = state.playlist[index];
    if (track.localPath == null) return;

    state = state.copyWith(
      currentTrack: track,
      currentIndex: index,
    );

    await _audioService.play(track.localPath!);
  }

  void toggleShuffle() {
    state = state.copyWith(isShuffled: !state.isShuffled);
    // Note: Actual shuffle implementation would reorder playlist
  }

  void toggleRepeat() {
    final modes = RepeatMode.values;
    final currentIndex = modes.indexOf(state.repeatMode);
    final nextIndex = (currentIndex + 1) % modes.length;
    state = state.copyWith(repeatMode: modes[nextIndex]);
  }

  Future<void> setVolume(double volume) async {
    await _audioService.setVolume(volume);
    state = state.copyWith(volume: volume);
  }

  void _onTrackComplete() {
    switch (state.repeatMode) {
      case RepeatMode.one:
        seek(Duration.zero);
        play();
        break;
      case RepeatMode.all:
        playNext();
        break;
      case RepeatMode.off:
        if (state.hasNext) {
          playNext();
        } else {
          state = state.copyWith(isPlaying: false);
        }
        break;
    }
  }

  Future<void> stop() async {
    await _audioService.stop();
    state = state.copyWith(
      isPlaying: false,
      position: Duration.zero,
    );
  }

  void setPlaylist(List<Track> tracks) {
    state = state.copyWith(playlist: tracks);
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}

// Provider for player
final playerProvider = StateNotifierProvider<PlayerNotifier, PlayerState>((ref) {
  final audioService = ref.watch(audioPlayerServiceProvider);
  return PlayerNotifier(audioService);
});

// Convenience providers
final currentTrackProvider = Provider<Track?>((ref) {
  return ref.watch(playerProvider).currentTrack;
});

final isPlayingProvider = Provider<bool>((ref) {
  return ref.watch(playerProvider).isPlaying;
});

final playerProgressProvider = Provider<double>((ref) {
  return ref.watch(playerProvider).progress;
});
