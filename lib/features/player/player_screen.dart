import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/providers/player_provider.dart';
import '../../core/providers/tracks_provider.dart';
import '../../core/services/audio_player_service.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final completedTracks = ref.watch(completedTracksProvider);

    return Scaffold(
      body: SafeArea(
        child: playerState.currentTrack != null
            ? _buildPlayer(context, ref, playerState)
            : _buildEmptyState(context, ref, completedTracks),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref, List completedTracks) {
    if (completedTracks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_off,
              size: 64,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 16),
            Text(
              'No music yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Download some tracks to start playing',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 24),
        Text(
          'Select a track to play',
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey[400],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: completedTracks.length,
            itemBuilder: (context, index) {
              final track = completedTracks[index];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: track.thumbnailUrl,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 48,
                      height: 48,
                      color: Colors.grey[800],
                      child: const Icon(Icons.music_note),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 48,
                      height: 48,
                      color: Colors.grey[800],
                      child: const Icon(Icons.music_note),
                    ),
                  ),
                ),
                title: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(track.artist),
                onTap: () {
                  ref.read(playerProvider.notifier).playTrack(
                    track,
                    playlist: completedTracks,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlayer(BuildContext context, WidgetRef ref, PlayerState playerState) {
    final track = playerState.currentTrack!;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),

          // Album Art
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: track.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[800],
                  child: const Icon(
                    Icons.music_note,
                    size: 100,
                    color: Colors.white54,
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[800],
                  child: const Icon(
                    Icons.music_note,
                    size: 100,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 48),

          // Track Info
          Text(
            track.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            track.artist,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[400],
            ),
          ),

          const SizedBox(height: 32),

          // Progress Bar
          Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                ),
                child: Slider(
                  value: playerState.progress.clamp(0.0, 1.0),
                  onChanged: (value) {
                    ref.read(playerProvider.notifier).seekToProgress(value);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      playerState.position.toFormattedString(),
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      playerState.duration.toFormattedString(),
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  Icons.shuffle,
                  color: playerState.isShuffled
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                iconSize: 28,
                onPressed: () {
                  ref.read(playerProvider.notifier).toggleShuffle();
                },
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.skip_previous),
                iconSize: 40,
                onPressed: playerState.hasPrevious || playerState.position.inSeconds > 3
                    ? () => ref.read(playerProvider.notifier).playPrevious()
                    : null,
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: IconButton(
                  icon: Icon(
                    playerState.isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                  iconSize: 48,
                  color: Colors.white,
                  onPressed: () {
                    ref.read(playerProvider.notifier).togglePlayPause();
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.skip_next),
                iconSize: 40,
                onPressed: playerState.hasNext
                    ? () => ref.read(playerProvider.notifier).playNext()
                    : null,
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: Icon(
                  _getRepeatIcon(playerState.repeatMode),
                  color: playerState.repeatMode != RepeatMode.off
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                iconSize: 28,
                onPressed: () {
                  ref.read(playerProvider.notifier).toggleRepeat();
                },
              ),
            ],
          ),

          const Spacer(),
        ],
      ),
    );
  }

  IconData _getRepeatIcon(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.off:
      case RepeatMode.all:
        return Icons.repeat;
      case RepeatMode.one:
        return Icons.repeat_one;
    }
  }
}
