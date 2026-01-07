import 'package:hive/hive.dart';

part 'track.g.dart';

@HiveType(typeId: 0)
class Track {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String artist;

  @HiveField(3)
  final String thumbnailUrl;

  @HiveField(4)
  final Duration duration;

  @HiveField(5)
  final String? localPath;

  @HiveField(6)
  final DownloadStatus status;

  @HiveField(7)
  final double progress;

  Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.thumbnailUrl,
    required this.duration,
    this.localPath,
    this.status = DownloadStatus.pending,
    this.progress = 0.0,
  });

  Track copyWith({
    String? id,
    String? title,
    String? artist,
    String? thumbnailUrl,
    Duration? duration,
    String? localPath,
    DownloadStatus? status,
    double? progress,
  }) {
    return Track(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      duration: duration ?? this.duration,
      localPath: localPath ?? this.localPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
    );
  }
}

@HiveType(typeId: 1)
enum DownloadStatus {
  @HiveField(0)
  pending,

  @HiveField(1)
  downloading,

  @HiveField(2)
  converting,

  @HiveField(3)
  completed,

  @HiveField(4)
  failed,
}
