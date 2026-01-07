import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../models/track.dart';

class YouTubeApi {
  final YoutubeExplode _yt = YoutubeExplode();

  Future<Track> getVideoInfo(String url) async {
    final video = await _yt.videos.get(url);

    return Track(
      id: video.id.value,
      title: video.title,
      artist: video.author,
      thumbnailUrl: video.thumbnails.highResUrl,
      duration: video.duration ?? Duration.zero,
    );
  }

  Future<List<Track>> searchVideos(String query, {int limit = 20}) async {
    final searchList = await _yt.search.search(query);
    final results = <Track>[];

    for (final result in searchList.take(limit)) {
      if (result is SearchVideo) {
        results.add(Track(
          id: result.id.value,
          title: result.title,
          artist: result.author,
          thumbnailUrl: result.thumbnails.highResUrl,
          duration: result.duration ?? Duration.zero,
        ));
      }
    }

    return results;
  }

  Future<List<Track>> getPlaylist(String playlistUrl) async {
    final playlist = await _yt.playlists.get(playlistUrl);
    final videos = await _yt.playlists.getVideos(playlist.id).toList();

    return videos.map((video) => Track(
      id: video.id.value,
      title: video.title,
      artist: video.author,
      thumbnailUrl: video.thumbnails.highResUrl,
      duration: video.duration ?? Duration.zero,
    )).toList();
  }

  Future<StreamManifest> getStreamManifest(String videoId) async {
    return await _yt.videos.streamsClient.getManifest(videoId);
  }

  void dispose() {
    _yt.close();
  }
}
