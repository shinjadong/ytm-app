import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/track.dart';
import '../services/download_service.dart';
import 'tracks_provider.dart';

// Download queue state
class DownloadQueueState {
  final List<Track> queue;
  final Track? currentDownload;
  final bool isProcessing;

  const DownloadQueueState({
    this.queue = const [],
    this.currentDownload,
    this.isProcessing = false,
  });

  DownloadQueueState copyWith({
    List<Track>? queue,
    Track? currentDownload,
    bool? isProcessing,
    bool clearCurrentDownload = false,
  }) {
    return DownloadQueueState(
      queue: queue ?? this.queue,
      currentDownload: clearCurrentDownload ? null : (currentDownload ?? this.currentDownload),
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }

  int get totalItems => queue.length + (currentDownload != null ? 1 : 0);

  List<Track> get allItems => [
    if (currentDownload != null) currentDownload!,
    ...queue,
  ];
}

class DownloadQueueNotifier extends StateNotifier<DownloadQueueState> {
  final DownloadService _downloadService;
  final TracksNotifier _tracksNotifier;

  DownloadQueueNotifier(this._downloadService, this._tracksNotifier)
      : super(const DownloadQueueState());

  Future<void> addToQueue(Track track) async {
    // Check if already in queue or downloading
    if (state.queue.any((t) => t.id == track.id) ||
        state.currentDownload?.id == track.id) {
      return;
    }

    state = state.copyWith(
      queue: [...state.queue, track.copyWith(status: DownloadStatus.pending)],
    );

    // Start processing if not already
    if (!state.isProcessing) {
      _processQueue();
    }
  }

  Future<void> addMultipleToQueue(List<Track> tracks) async {
    for (final track in tracks) {
      await addToQueue(track);
    }
  }

  void removeFromQueue(String trackId) {
    state = state.copyWith(
      queue: state.queue.where((t) => t.id != trackId).toList(),
    );
  }

  void clearQueue() {
    state = state.copyWith(
      queue: [],
    );
  }

  void cancelCurrentDownload() {
    // Note: Actual cancellation requires CancelToken in Dio
    // For now, we just move to next item
    if (state.currentDownload != null) {
      state = state.copyWith(clearCurrentDownload: true);
    }
  }

  Future<void> _processQueue() async {
    if (state.isProcessing) return;

    state = state.copyWith(isProcessing: true);

    while (state.queue.isNotEmpty) {
      final track = state.queue.first;

      // Move from queue to current
      state = state.copyWith(
        queue: state.queue.skip(1).toList(),
        currentDownload: track.copyWith(status: DownloadStatus.downloading),
      );

      try {
        final localPath = await _downloadService.downloadAndConvert(
          track,
          onProgress: (progress) {
            _updateCurrentProgress(progress);
          },
          onStatusChange: (status) {
            _updateCurrentStatus(status);
          },
        );

        // Save completed track
        final completedTrack = track.copyWith(
          status: DownloadStatus.completed,
          localPath: localPath,
          progress: 1.0,
        );
        await _tracksNotifier.addTrack(completedTrack);

      } catch (e) {
        // Save failed track
        final failedTrack = track.copyWith(
          status: DownloadStatus.failed,
          progress: 0.0,
        );
        await _tracksNotifier.addTrack(failedTrack);
      }

      // Clear current download
      state = state.copyWith(clearCurrentDownload: true);
    }

    state = state.copyWith(isProcessing: false);
  }

  void _updateCurrentProgress(double progress) {
    if (state.currentDownload != null) {
      state = state.copyWith(
        currentDownload: state.currentDownload!.copyWith(progress: progress),
      );
    }
  }

  void _updateCurrentStatus(DownloadStatus status) {
    if (state.currentDownload != null) {
      state = state.copyWith(
        currentDownload: state.currentDownload!.copyWith(status: status),
      );
    }
  }

  Future<void> retryFailed(Track track) async {
    await addToQueue(track.copyWith(
      status: DownloadStatus.pending,
      progress: 0.0,
    ));
  }
}

// Provider for download queue
final downloadQueueProvider =
    StateNotifierProvider<DownloadQueueNotifier, DownloadQueueState>((ref) {
  final downloadService = ref.watch(downloadServiceProvider);
  final tracksNotifier = ref.watch(tracksProvider.notifier);
  return DownloadQueueNotifier(downloadService, tracksNotifier);
});

// Convenience providers
final currentDownloadProvider = Provider<Track?>((ref) {
  return ref.watch(downloadQueueProvider).currentDownload;
});

final downloadQueueCountProvider = Provider<int>((ref) {
  return ref.watch(downloadQueueProvider).totalItems;
});

final isDownloadingProvider = Provider<bool>((ref) {
  return ref.watch(downloadQueueProvider).isProcessing;
});
