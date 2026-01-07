import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/models/track.dart';
import '../../core/providers/download_queue_provider.dart';
import '../../core/providers/tracks_provider.dart';

class DownloadScreen extends ConsumerWidget {
  const DownloadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queueState = ref.watch(downloadQueueProvider);
    final completedTracks = ref.watch(completedTracksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: [
          if (completedTracks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Clear completed',
              onPressed: () => _showClearDialog(context, ref),
            ),
        ],
      ),
      body: _buildBody(context, ref, queueState, completedTracks),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    DownloadQueueState queueState,
    List<Track> completedTracks,
  ) {
    final allItems = [...queueState.allItems, ...completedTracks];

    if (allItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.download_outlined,
              size: 64,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 16),
            Text(
              'No downloads yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Paste a YouTube URL or search to get started',
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: allItems.length,
      itemBuilder: (context, index) {
        final track = allItems[index];
        return DownloadItemCard(
          track: track,
          onCancel: () {
            if (track.status == DownloadStatus.pending) {
              ref.read(downloadQueueProvider.notifier).removeFromQueue(track.id);
            }
          },
          onRetry: () {
            ref.read(downloadQueueProvider.notifier).retryFailed(track);
          },
          onDelete: () {
            ref.read(tracksProvider.notifier).removeTrack(track.id);
          },
        );
      },
    );
  }

  void _showClearDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear completed?'),
        content: const Text('This will remove all completed downloads from the list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(tracksProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class DownloadItemCard extends StatelessWidget {
  final Track track;
  final VoidCallback? onCancel;
  final VoidCallback? onRetry;
  final VoidCallback? onDelete;

  const DownloadItemCard({
    super.key,
    required this.track,
    this.onCancel,
    this.onRetry,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: track.thumbnailUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 64,
                  height: 64,
                  color: Colors.grey[800],
                  child: const Icon(Icons.music_note),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 64,
                  height: 64,
                  color: Colors.grey[800],
                  child: const Icon(Icons.error),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getStatusText(),
                    style: TextStyle(
                      fontSize: 12,
                      color: _getStatusColor(),
                    ),
                  ),
                  if (_showProgress()) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: track.progress,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ],
              ),
            ),

            // Actions
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  String _getStatusText() {
    switch (track.status) {
      case DownloadStatus.pending:
        return 'Waiting...';
      case DownloadStatus.downloading:
        return 'Downloading... ${(track.progress * 100).toInt()}%';
      case DownloadStatus.converting:
        return 'Converting to MP3...';
      case DownloadStatus.completed:
        return 'Completed';
      case DownloadStatus.failed:
        return 'Failed';
    }
  }

  Color _getStatusColor() {
    switch (track.status) {
      case DownloadStatus.pending:
        return Colors.grey;
      case DownloadStatus.downloading:
      case DownloadStatus.converting:
        return Colors.blue;
      case DownloadStatus.completed:
        return Colors.green;
      case DownloadStatus.failed:
        return Colors.red;
    }
  }

  bool _showProgress() {
    return track.status == DownloadStatus.downloading ||
           track.status == DownloadStatus.converting;
  }

  Widget _buildActionButton() {
    switch (track.status) {
      case DownloadStatus.pending:
        return IconButton(
          icon: const Icon(Icons.close),
          onPressed: onCancel,
        );
      case DownloadStatus.downloading:
      case DownloadStatus.converting:
        return const SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      case DownloadStatus.completed:
        return IconButton(
          icon: const Icon(Icons.check_circle, color: Colors.green),
          onPressed: onDelete,
        );
      case DownloadStatus.failed:
        return IconButton(
          icon: const Icon(Icons.refresh, color: Colors.red),
          onPressed: onRetry,
        );
    }
  }
}
