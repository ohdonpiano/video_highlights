import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import '../models/app_settings.dart';
import '../models/video_file.dart';
import '../services/file_manager_service.dart';
import '../services/video_processing_service.dart';

// Provider per le impostazioni dell'app
final appSettingsProvider = StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  return AppSettingsNotifier();
});

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier() : super(AppSettings(inputDirectory: '', outputDirectory: '')) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final defaultSettings = await AppSettings.getDefault();
    state = defaultSettings;
  }

  void updateInputDirectory(String path) {
    state = state.copyWith(inputDirectory: path);
  }

  void updateOutputDirectory(String path) {
    state = state.copyWith(outputDirectory: path);
  }

  void updateSettings(AppSettings newSettings) {
    state = newSettings;
  }
}

// Provider per il servizio di gestione file
final fileManagerProvider = Provider<FileManagerService>((ref) {
  return FileManagerService();
});

// Provider per il servizio di processing video
final videoProcessingProvider = Provider<VideoProcessingService>((ref) {
  return VideoProcessingService();
});

// Provider per la lista dei video nella cartella selezionata
final videoListProvider = StreamProvider.autoDispose<List<VideoFile>>((ref) {
  final fileManager = ref.watch(fileManagerProvider);
  final settings = ref.watch(appSettingsProvider);

  if (settings.inputDirectory.isEmpty) {
    return Stream.value([]);
  }

  return fileManager.watchDirectory(settings.inputDirectory);
});

// Provider per lo stato del processing
final processingStateProvider = StateNotifierProvider<ProcessingStateNotifier, ProcessingState>((ref) {
  final videoProcessingService = ref.watch(videoProcessingProvider);
  final fileManagerService = ref.watch(fileManagerProvider);
  final settings = ref.watch(appSettingsProvider);

  return ProcessingStateNotifier(
    videoProcessingService,
    fileManagerService,
    settings,
  );
});

class ProcessingState {
  final Map<String, VideoFile> processingVideos;
  final List<String> completedVideos;
  final List<String> errorVideos;
  final bool isProcessing;
  final String? currentProcessingId;

  const ProcessingState({
    this.processingVideos = const {},
    this.completedVideos = const [],
    this.errorVideos = const [],
    this.isProcessing = false,
    this.currentProcessingId,
  });

  ProcessingState copyWith({
    Map<String, VideoFile>? processingVideos,
    List<String>? completedVideos,
    List<String>? errorVideos,
    bool? isProcessing,
    String? currentProcessingId,
  }) {
    return ProcessingState(
      processingVideos: processingVideos ?? this.processingVideos,
      completedVideos: completedVideos ?? this.completedVideos,
      errorVideos: errorVideos ?? this.errorVideos,
      isProcessing: isProcessing ?? this.isProcessing,
      currentProcessingId: currentProcessingId ?? this.currentProcessingId,
    );
  }
}

class ProcessingStateNotifier extends StateNotifier<ProcessingState> {
  final VideoProcessingService _videoProcessingService;
  final FileManagerService _fileManagerService;
  final AppSettings _settings;
  final Logger _logger = Logger('ProcessingStateNotifier');

  ProcessingStateNotifier(
    this._videoProcessingService,
    this._fileManagerService,
    this._settings,
  ) : super(const ProcessingState());

  Future<void> processVideo(VideoFile videoFile) async {
    if (state.isProcessing) return;

    state = state.copyWith(
      isProcessing: true,
      currentProcessingId: videoFile.id,
    );

    _updateVideoStatus(videoFile.id, videoFile.copyWith(
      status: VideoProcessingStatus.analyzing,
      progress: 0.0,
    ));

    try {
      // Ottieni la durata del video
      final duration = await _videoProcessingService.getVideoDuration(videoFile.file);
      if (duration == null) {
        throw Exception('Impossibile ottenere la durata del video');
      }

      _updateVideoStatus(videoFile.id, videoFile.copyWith(
        duration: duration,
        progress: 0.1,
      ));

      // Analizza il video per trovare gli highlights
      _updateVideoStatus(videoFile.id, videoFile.copyWith(
        status: VideoProcessingStatus.extractingHighlights,
        progress: 0.2,
      ));

      final highlights = await _videoProcessingService.analyzeVideoForHighlights(
        videoFile.file,
        duration,
        (progress) {
          _updateVideoStatus(videoFile.id, videoFile.copyWith(
            progress: 0.2 + (progress * 0.5),
          ));
        },
      );

      if (highlights.isEmpty) {
        throw Exception('Nessun highlight trovato nel video');
      }

      // Prepara il file di output
      await _fileManagerService.ensureOutputDirectoryExists(_settings.outputDirectory);
      final outputPath = _fileManagerService.generateOutputFileName(videoFile, _settings);

      // Renderizza gli highlights
      _updateVideoStatus(videoFile.id, videoFile.copyWith(
        status: VideoProcessingStatus.rendering,
        highlights: highlights,
        progress: 0.7,
      ));

      final outputFile = await _videoProcessingService.renderHighlights(
        videoFile.file,
        highlights,
        outputPath,
        (progress) {
          _updateVideoStatus(videoFile.id, videoFile.copyWith(
            progress: 0.7 + (progress * 0.3),
          ));
        },
      );

      // Completato
      _updateVideoStatus(videoFile.id, videoFile.copyWith(
        status: VideoProcessingStatus.completed,
        progress: 1.0,
        outputPath: outputFile,
      ));

      state = state.copyWith(
        completedVideos: [...state.completedVideos, videoFile.id],
        isProcessing: false,
        currentProcessingId: null,
      );

      _logger.info('Video processing completed for ${videoFile.name}');

    } catch (e) {
      _logger.severe('Error processing video ${videoFile.name}: $e');

      _updateVideoStatus(videoFile.id, videoFile.copyWith(
        status: VideoProcessingStatus.error,
        errorMessage: e.toString(),
      ));

      state = state.copyWith(
        errorVideos: [...state.errorVideos, videoFile.id],
        isProcessing: false,
        currentProcessingId: null,
      );
    }
  }

  void _updateVideoStatus(String videoId, VideoFile updatedVideo) {
    final updatedMap = Map<String, VideoFile>.from(state.processingVideos);
    updatedMap[videoId] = updatedVideo;

    state = state.copyWith(processingVideos: updatedMap);
  }

  void resetVideoStatus(String videoId) {
    final updatedMap = Map<String, VideoFile>.from(state.processingVideos);
    updatedMap.remove(videoId);

    final updatedCompleted = state.completedVideos.where((id) => id != videoId).toList();
    final updatedErrors = state.errorVideos.where((id) => id != videoId).toList();

    state = state.copyWith(
      processingVideos: updatedMap,
      completedVideos: updatedCompleted,
      errorVideos: updatedErrors,
    );
  }

  void clearAllProcessing() {
    state = const ProcessingState();
  }
}
