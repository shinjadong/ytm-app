import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

class RecentDownloads extends ConsumerWidget {
  const RecentDownloads({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Connect to actual downloads provider
    return ListView.builder(
      itemCount: 0, // Replace with actual data
      itemBuilder: (context, index) {
        return const TrackListTile();
      },
    );
  }
}

class TrackListTile extends StatelessWidget {
  const TrackListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 56,
          height: 56,
          color: Colors.grey[800],
          child: const Icon(Icons.music_note),
        ),
      ),
      title: const Text(
        'Track Title',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: const Text(
        'Artist Name',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.more_vert),
        onPressed: () {},
      ),
      onTap: () {
        // Play track
      },
    );
  }
}
