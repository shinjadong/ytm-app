import 'dart:io';
import 'package:dio/dio.dart';
import 'package:ffmpeg_kit_flutter_audio/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_audio/return_code.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/youtube_api.dart';
import '../models/track.dart';

final downloadServiceProvider = Provider((ref) => DownloadService());

class DownloadService {
  final YouTubeApi _youtubeApi = YouTubeApi();
  final Dio _dio = Dio();

  Future<String> downloadAndConvert(
    Track track, {
    Function(double)? onProgress,
    Function(DownloadStatus)? onStatusChange,
  }) async {
    try {
      onStatusChange?.call(DownloadStatus.downloading);

      // Get audio stream
      final manifest = await _youtubeApi.getStreamManifest(track.id);
      final audioStream = manifest.audioOnly.withHighestBitrate();

      // Download to temp file
      final tempDir = await getTemporaryDirectory();
      final tempPath = '${tempDir.path}/${track.id}.webm';

      await _dio.download(
        audioStream.url.toString(),
        tempPath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            onProgress?.call(received / total * 0.7); // 70% for download
          }
        },
      );

      onStatusChange?.call(DownloadStatus.converting);

      // Convert to MP3
      final musicDir = await _getMusicDirectory();
      final outputPath = '$musicDir/${_sanitizeFileName(track.title)}.mp3';

      final session = await FFmpegKit.execute(
        '-i "$tempPath" -vn -ar 44100 -ac 2 -b:a 320k -metadata title="${track.title}" -metadata artist="${track.artist}" "$outputPath"'
      );

      final returnCode = await session.getReturnCode();

      // Clean up temp file
      await File(tempPath).delete();

      if (ReturnCode.isSuccess(returnCode)) {
        onProgress?.call(1.0);
        onStatusChange?.call(DownloadStatus.completed);
        return outputPath;
      } else {
        throw Exception('FFmpeg conversion failed');
      }
    } catch (e) {
      onStatusChange?.call(DownloadStatus.failed);
      rethrow;
    }
  }

  Future<String> _getMusicDirectory() async {
    if (Platform.isAndroid) {
      return '/storage/emulated/0/Music/YTM';
    } else {
      final dir = await getApplicationDocumentsDirectory();
      return '${dir.path}/Music';
    }
  }

  String _sanitizeFileName(String name) {
    return name.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
  }

  void dispose() {
    _youtubeApi.dispose();
  }
}
