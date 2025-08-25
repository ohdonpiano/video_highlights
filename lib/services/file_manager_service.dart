import 'dart:io';
import 'dart:async';
import 'package:path/path.dart' as path;
import 'package:logging/logging.dart';
import '../models/video_file.dart';
import '../models/app_settings.dart';

class FileManagerService {
  final Logger _logger = Logger('FileManagerService');
  StreamController<List<VideoFile>>? _videosController;
  Timer? _watchTimer;

  static const List<String> supportedExtensions = [
    '.mp4', '.mov', '.avi', '.mkv', '.m4v', '.3gp', '.wmv', '.flv'
  ];

  Stream<List<VideoFile>> watchDirectory(String directoryPath) {
    _videosController?.close();
    _videosController = StreamController<List<VideoFile>>.broadcast();

    if (directoryPath.isEmpty) {
      _videosController!.add([]);
      return _videosController!.stream;
    }

    _startWatching(directoryPath);
    return _videosController!.stream;
  }

  void _startWatching(String directoryPath) {
    _watchTimer?.cancel();

    // Scansione iniziale
    _scanDirectory(directoryPath);

    // Avvia il polling ogni 5 secondi per rilevare nuovi file
    _watchTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _scanDirectory(directoryPath);
    });
  }

  Future<void> _scanDirectory(String directoryPath) async {
    try {
      final directory = Directory(directoryPath);
      if (!directory.existsSync()) {
        _videosController?.add([]);
        return;
      }

      final videoFiles = <VideoFile>[];

      await for (final entity in directory.list()) {
        if (entity is File && _isVideoFile(entity)) {
          final videoFile = await _createVideoFileFromPath(entity);
          if (videoFile != null) {
            videoFiles.add(videoFile);
          }
        }
      }

      // Ordina per data di modifica (più recenti prima)
      videoFiles.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _videosController?.add(videoFiles);
    } catch (e) {
      _logger.severe('Error scanning directory: $e');
      _videosController?.add([]);
    }
  }

  bool _isVideoFile(File file) {
    final extension = path.extension(file.path).toLowerCase();
    return supportedExtensions.contains(extension);
  }

  Future<VideoFile?> _createVideoFileFromPath(File file) async {
    try {
      final stat = await file.stat();
      final fileName = path.basenameWithoutExtension(file.path);

      return VideoFile(
        id: _generateFileId(file.path),
        file: file,
        name: fileName,
        sizeBytes: stat.size,
        createdAt: stat.modified,
        status: VideoProcessingStatus.pending,
      );
    } catch (e) {
      _logger.warning('Error creating VideoFile for ${file.path}: $e');
      return null;
    }
  }

  String _generateFileId(String filePath) {
    return filePath.hashCode.abs().toString();
  }

  Future<void> ensureOutputDirectoryExists(String outputPath) async {
    try {
      final directory = Directory(outputPath);
      if (!directory.existsSync()) {
        await directory.create(recursive: true);
        _logger.info('Created output directory: $outputPath');
      }
    } catch (e) {
      _logger.severe('Error creating output directory: $e');
      rethrow;
    }
  }

  String generateOutputFileName(VideoFile videoFile, AppSettings settings) {
    final timestamp = DateTime.now().toIso8601String().split('T')[0];
    final baseName = path.basenameWithoutExtension(videoFile.file.path);
    return path.join(
      settings.outputDirectory,
      '${baseName}_highlights_$timestamp.mp4'
    );
  }

  Future<List<File>> getExistingHighlights(AppSettings settings) async {
    try {
      final directory = Directory(settings.outputDirectory);
      if (!directory.existsSync()) return [];

      final highlights = <File>[];

      await for (final entity in directory.list()) {
        if (entity is File &&
            entity.path.contains('_highlights_') &&
            _isVideoFile(entity)) {
          highlights.add(entity);
        }
      }

      return highlights;
    } catch (e) {
      _logger.warning('Error getting existing highlights: $e');
      return [];
    }
  }

  Future<bool> deleteFile(File file) async {
    try {
      if (file.existsSync()) {
        await file.delete();
        _logger.info('Deleted file: ${file.path}');
        return true;
      }
      return false;
    } catch (e) {
      _logger.severe('Error deleting file ${file.path}: $e');
      return false;
    }
  }

  Future<int> getDirectorySize(String directoryPath) async {
    try {
      final directory = Directory(directoryPath);
      if (!directory.existsSync()) return 0;

      int totalSize = 0;

      await for (final entity in directory.list(recursive: true)) {
        if (entity is File) {
          final stat = await entity.stat();
          totalSize += stat.size;
        }
      }

      return totalSize;
    } catch (e) {
      _logger.warning('Error calculating directory size: $e');
      return 0;
    }
  }

  String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  void dispose() {
    _watchTimer?.cancel();
    _videosController?.close();
    _videosController = null;
  }
}
