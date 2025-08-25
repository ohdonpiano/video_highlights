import 'dart:io';

enum VideoProcessingStatus {
  pending,
  analyzing,
  extractingHighlights,
  rendering,
  completed,
  error
}

class VideoFile {
  final String id;
  final File file;
  final String name;
  final int sizeBytes;
  final Duration? duration;
  final VideoProcessingStatus status;
  final double progress;
  final String? errorMessage;
  final DateTime createdAt;
  final List<VideoSegment> highlights;
  final String? outputPath;

  VideoFile({
    required this.id,
    required this.file,
    required this.name,
    required this.sizeBytes,
    this.duration,
    this.status = VideoProcessingStatus.pending,
    this.progress = 0.0,
    this.errorMessage,
    required this.createdAt,
    this.highlights = const [],
    this.outputPath,
  });

  VideoFile copyWith({
    String? id,
    File? file,
    String? name,
    int? sizeBytes,
    Duration? duration,
    VideoProcessingStatus? status,
    double? progress,
    String? errorMessage,
    DateTime? createdAt,
    List<VideoSegment>? highlights,
    String? outputPath,
  }) {
    return VideoFile(
      id: id ?? this.id,
      file: file ?? this.file,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      highlights: highlights ?? this.highlights,
      outputPath: outputPath ?? this.outputPath,
    );
  }

  String get fileSizeFormatted {
    final kb = sizeBytes / 1024;
    final mb = kb / 1024;
    final gb = mb / 1024;

    if (gb >= 1) {
      return '${gb.toStringAsFixed(1)} GB';
    } else if (mb >= 1) {
      return '${mb.toStringAsFixed(1)} MB';
    } else {
      return '${kb.toStringAsFixed(1)} KB';
    }
  }

  String get durationFormatted {
    if (duration == null) return 'N/A';
    final hours = duration!.inHours;
    final minutes = duration!.inMinutes.remainder(60);
    final seconds = duration!.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '$minutes:${seconds.toString().padLeft(2, '0')}';
    }
  }
}

class VideoSegment {
  final Duration startTime;
  final Duration endTime;
  final double confidence;
  final String reason;
  final SegmentType type;

  VideoSegment({
    required this.startTime,
    required this.endTime,
    required this.confidence,
    required this.reason,
    required this.type,
  });

  Duration get duration => endTime - startTime;

  String get durationFormatted {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String get startTimeFormatted {
    final minutes = startTime.inMinutes;
    final seconds = startTime.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

enum SegmentType {
  motion,
  audio,
  scene,
  face,
  object
}
