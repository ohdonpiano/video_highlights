import 'dart:io';
import 'dart:math';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as path;
import '../models/video_file.dart';

class VideoProcessingService {
  final Logger _logger = Logger('VideoProcessingService');

  Future<Duration?> getVideoDuration(File videoFile) async {
    try {
      final session = await FFmpegKit.execute(
        '-i "${videoFile.path}" -f null -'
      );

      final output = await session.getAllLogsAsString();
      final durationRegex = RegExp(r'Duration: (\d{2}):(\d{2}):(\d{2})\.(\d{2})');
      final match = durationRegex.firstMatch(output!);

      if (match != null) {
        final hours = int.parse(match.group(1)!);
        final minutes = int.parse(match.group(2)!);
        final seconds = int.parse(match.group(3)!);
        final centiseconds = int.parse(match.group(4)!);

        return Duration(
          hours: hours,
          minutes: minutes,
          seconds: seconds,
          milliseconds: centiseconds * 10,
        );
      }
    } catch (e) {
      _logger.severe('Error getting video duration: $e');
    }
    return null;
  }

  Future<List<VideoSegment>> analyzeVideoForHighlights(
    File videoFile,
    Duration videoDuration,
    Function(double) onProgress,
  ) async {
    final highlights = <VideoSegment>[];

    try {
      // Analisi del movimento
      final motionSegments = await _analyzeMotion(videoFile, videoDuration, onProgress);
      highlights.addAll(motionSegments);

      // Analisi audio per rilevare picchi di volume
      final audioSegments = await _analyzeAudio(videoFile, videoDuration, onProgress);
      highlights.addAll(audioSegments);

      // Rilevamento di cambi di scena
      final sceneSegments = await _analyzeSceneChanges(videoFile, videoDuration, onProgress);
      highlights.addAll(sceneSegments);

      // Ordina per tempo di inizio e rimuovi sovrapposizioni
      highlights.sort((a, b) => a.startTime.compareTo(b.startTime));
      return _mergeOverlappingSegments(highlights);

    } catch (e) {
      _logger.severe('Error analyzing video: $e');
      rethrow;
    }
  }

  Future<List<VideoSegment>> _analyzeMotion(
    File videoFile,
    Duration videoDuration,
    Function(double) onProgress,
  ) async {
    final segments = <VideoSegment>[];

    // Estrai frame ogni 2 secondi per analisi del movimento
    final tempDir = Directory.systemTemp.createTempSync();
    final framesPath = path.join(tempDir.path, 'frames_%04d.jpg');

    try {
      final session = await FFmpegKit.execute(
        '-i "${videoFile.path}" -vf "fps=0.5" "$framesPath"'
      );

      if (ReturnCode.isSuccess(await session.getReturnCode())) {
        // Analizza i frame per rilevare movimento
        final frameFiles = tempDir.listSync()
            .where((f) => f.path.endsWith('.jpg'))
            .cast<File>()
            .toList();

        frameFiles.sort((a, b) => a.path.compareTo(b.path));

        for (int i = 1; i < frameFiles.length; i++) {
          final motionScore = await _calculateMotionBetweenFrames(
            frameFiles[i - 1],
            frameFiles[i],
          );

          if (motionScore > 0.3) { // Soglia per movimento significativo
            final startTime = Duration(seconds: (i - 1) * 2);
            final endTime = Duration(seconds: min(i * 2 + 5, videoDuration.inSeconds));

            segments.add(VideoSegment(
              startTime: startTime,
              endTime: endTime,
              confidence: motionScore,
              reason: 'Movimento rilevato',
              type: SegmentType.motion,
            ));
          }

          onProgress(i / frameFiles.length * 0.4); // 40% del progresso totale
        }
      }
    } finally {
      tempDir.deleteSync(recursive: true);
    }

    return segments;
  }

  Future<double> _calculateMotionBetweenFrames(File frame1, File frame2) async {
    // Simulazione del calcolo del movimento tra frame
    // In una implementazione reale, useresti algoritmi di computer vision
    final random = Random();
    return random.nextDouble();
  }

  Future<List<VideoSegment>> _analyzeAudio(
    File videoFile,
    Duration videoDuration,
    Function(double) onProgress,
  ) async {
    final segments = <VideoSegment>[];

    try {
      // Estrai informazioni audio
      final tempAudioFile = File(path.join(
        Directory.systemTemp.path,
        'temp_audio_${DateTime.now().millisecondsSinceEpoch}.wav'
      ));

      final session = await FFmpegKit.execute(
        '-i "${videoFile.path}" -vn -acodec pcm_s16le -ar 44100 -ac 2 "${tempAudioFile.path}"'
      );

      if (ReturnCode.isSuccess(await session.getReturnCode())) {
        // Analizza i livelli audio per trovare picchi
        final audioAnalysis = await _analyzeAudioLevels(tempAudioFile, videoDuration);

        for (final peak in audioAnalysis) {
          segments.add(VideoSegment(
            startTime: peak['start'],
            endTime: peak['end'],
            confidence: peak['confidence'],
            reason: 'Picco audio rilevato',
            type: SegmentType.audio,
          ));
        }

        tempAudioFile.deleteSync();
      }

      onProgress(0.7); // 70% del progresso totale
    } catch (e) {
      _logger.warning('Error analyzing audio: $e');
    }

    return segments;
  }

  Future<List<Map<String, dynamic>>> _analyzeAudioLevels(
    File audioFile,
    Duration videoDuration,
  ) async {
    final peaks = <Map<String, dynamic>>[];

    // Simulazione dell'analisi audio
    // In una implementazione reale, analizzeresti i livelli RMS dell'audio
    final random = Random();
    final segmentCount = videoDuration.inSeconds ~/ 10;

    for (int i = 0; i < segmentCount; i++) {
      if (random.nextDouble() > 0.7) { // 30% di probabilità di picco
        peaks.add({
          'start': Duration(seconds: i * 10),
          'end': Duration(seconds: (i * 10) + 5),
          'confidence': 0.5 + random.nextDouble() * 0.5,
        });
      }
    }

    return peaks;
  }

  Future<List<VideoSegment>> _analyzeSceneChanges(
    File videoFile,
    Duration videoDuration,
    Function(double) onProgress,
  ) async {
    final segments = <VideoSegment>[];

    try {
      // Rileva cambi di scena usando ffmpeg
      final session = await FFmpegKit.execute(
        '-i "${videoFile.path}" -vf "select=\'gt(scene,0.3)\',showinfo" -f null -'
      );

      final output = await session.getAllLogsAsString();
      final sceneRegex = RegExp(r'pts_time:(\d+\.?\d*)');
      final matches = sceneRegex.allMatches(output!);

      for (final match in matches) {
        final timeSeconds = double.parse(match.group(1)!);
        final startTime = Duration(milliseconds: (timeSeconds * 1000).round());
        final endTime = Duration(
          milliseconds: min(
            (timeSeconds * 1000).round() + 8000,
            videoDuration.inMilliseconds,
          )
        );

        segments.add(VideoSegment(
          startTime: startTime,
          endTime: endTime,
          confidence: 0.6,
          reason: 'Cambio di scena',
          type: SegmentType.scene,
        ));
      }

      onProgress(1.0); // 100% del progresso
    } catch (e) {
      _logger.warning('Error analyzing scene changes: $e');
    }

    return segments;
  }

  List<VideoSegment> _mergeOverlappingSegments(List<VideoSegment> segments) {
    if (segments.isEmpty) return [];

    final merged = <VideoSegment>[];
    var current = segments.first;

    for (int i = 1; i < segments.length; i++) {
      final next = segments[i];

      if (current.endTime.inMilliseconds >= next.startTime.inMilliseconds) {
        // Sovrapposizione: unisci i segmenti
        current = VideoSegment(
          startTime: current.startTime,
          endTime: Duration(
            milliseconds: max(
              current.endTime.inMilliseconds,
              next.endTime.inMilliseconds,
            )
          ),
          confidence: max(current.confidence, next.confidence),
          reason: '${current.reason}, ${next.reason}',
          type: current.confidence > next.confidence ? current.type : next.type,
        );
      } else {
        merged.add(current);
        current = next;
      }
    }

    merged.add(current);
    return merged;
  }

  Future<String> renderHighlights(
    File sourceVideo,
    List<VideoSegment> highlights,
    String outputPath,
    Function(double) onProgress,
  ) async {
    try {
      final outputFile = File(outputPath);

      // Crea una lista di filtri per concatenare i segmenti
      final filters = <String>[];
      final inputs = <String>[];

      for (int i = 0; i < highlights.length; i++) {
        final segment = highlights[i];
        final startSeconds = segment.startTime.inMilliseconds / 1000.0;
        final durationSeconds = segment.duration.inMilliseconds / 1000.0;

        inputs.add('-ss $startSeconds -t $durationSeconds -i "${sourceVideo.path}"');
        filters.add('[$i:v][$i:a]');
      }

      final inputsString = inputs.join(' ');
      final filtersString = '${filters.join('')}concat=n=${highlights.length}:v=1:a=1[outv][outa]';

      final ffmpegCommand = '$inputsString -filter_complex "$filtersString" -map "[outv]" -map "[outa]" -c:v libx264 -c:a aac "${outputFile.path}"';

      final session = await FFmpegKit.execute(ffmpegCommand);

      if (ReturnCode.isSuccess(await session.getReturnCode())) {
        onProgress(1.0);
        return outputFile.path;
      } else {
        throw Exception('Failed to render video highlights');
      }
    } catch (e) {
      _logger.severe('Error rendering highlights: $e');
      rethrow;
    }
  }
}
