import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class AppSettings {
  final String inputDirectory;
  final String outputDirectory;
  final double highlightThreshold;
  final int maxHighlightDuration;
  final int minHighlightDuration;
  final bool enableMotionDetection;
  final bool enableAudioAnalysis;
  final bool enableFaceDetection;
  final String videoQuality;
  final bool autoProcessNewVideos;

  AppSettings({
    required this.inputDirectory,
    required this.outputDirectory,
    this.highlightThreshold = 0.7,
    this.maxHighlightDuration = 30,
    this.minHighlightDuration = 3,
    this.enableMotionDetection = true,
    this.enableAudioAnalysis = true,
    this.enableFaceDetection = true,
    this.videoQuality = 'high',
    this.autoProcessNewVideos = true,
  });

  static Future<AppSettings> getDefault() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final homeDir = Platform.environment['HOME'] ?? documentsDir.parent.path;

    return AppSettings(
      inputDirectory: '',
      outputDirectory: path.join(homeDir, 'Movies', 'VideoHighlights'),
    );
  }

  AppSettings copyWith({
    String? inputDirectory,
    String? outputDirectory,
    double? highlightThreshold,
    int? maxHighlightDuration,
    int? minHighlightDuration,
    bool? enableMotionDetection,
    bool? enableAudioAnalysis,
    bool? enableFaceDetection,
    String? videoQuality,
    bool? autoProcessNewVideos,
  }) {
    return AppSettings(
      inputDirectory: inputDirectory ?? this.inputDirectory,
      outputDirectory: outputDirectory ?? this.outputDirectory,
      highlightThreshold: highlightThreshold ?? this.highlightThreshold,
      maxHighlightDuration: maxHighlightDuration ?? this.maxHighlightDuration,
      minHighlightDuration: minHighlightDuration ?? this.minHighlightDuration,
      enableMotionDetection: enableMotionDetection ?? this.enableMotionDetection,
      enableAudioAnalysis: enableAudioAnalysis ?? this.enableAudioAnalysis,
      enableFaceDetection: enableFaceDetection ?? this.enableFaceDetection,
      videoQuality: videoQuality ?? this.videoQuality,
      autoProcessNewVideos: autoProcessNewVideos ?? this.autoProcessNewVideos,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inputDirectory': inputDirectory,
      'outputDirectory': outputDirectory,
      'highlightThreshold': highlightThreshold,
      'maxHighlightDuration': maxHighlightDuration,
      'minHighlightDuration': minHighlightDuration,
      'enableMotionDetection': enableMotionDetection,
      'enableAudioAnalysis': enableAudioAnalysis,
      'enableFaceDetection': enableFaceDetection,
      'videoQuality': videoQuality,
      'autoProcessNewVideos': autoProcessNewVideos,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      inputDirectory: json['inputDirectory'] ?? '',
      outputDirectory: json['outputDirectory'] ?? '',
      highlightThreshold: (json['highlightThreshold'] ?? 0.7).toDouble(),
      maxHighlightDuration: json['maxHighlightDuration'] ?? 30,
      minHighlightDuration: json['minHighlightDuration'] ?? 3,
      enableMotionDetection: json['enableMotionDetection'] ?? true,
      enableAudioAnalysis: json['enableAudioAnalysis'] ?? true,
      enableFaceDetection: json['enableFaceDetection'] ?? true,
      videoQuality: json['videoQuality'] ?? 'high',
      autoProcessNewVideos: json['autoProcessNewVideos'] ?? true,
    );
  }
}
