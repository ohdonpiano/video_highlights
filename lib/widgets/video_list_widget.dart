import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../providers/app_providers.dart';
import '../models/video_file.dart';

class VideoListWidget extends ConsumerWidget {
  const VideoListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoListAsync = ref.watch(videoListProvider);
    final processingState = ref.watch(processingStateProvider);

    return videoListAsync.when(
      data: (videos) {
        if (videos.isEmpty) {
          return _buildEmptyState(context);
        }
        return _buildVideoList(context, ref, videos, processingState);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(context, error),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_file_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'Nessun video trovato',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Assicurati che la cartella selezionata contenga file video',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Errore nel caricamento dei video',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVideoList(
    BuildContext context,
    WidgetRef ref,
    List<VideoFile> videos,
    ProcessingState processingState,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        final processedVideo = processingState.processingVideos[video.id];
        final isCompleted = processingState.completedVideos.contains(video.id);
        final hasError = processingState.errorVideos.contains(video.id);

        return VideoCard(
          video: processedVideo ?? video,
          isCompleted: isCompleted,
          hasError: hasError,
          onProcess: () => _processVideo(ref, video),
          onReset: () => _resetVideo(ref, video.id),
        );
      },
    );
  }

  void _processVideo(WidgetRef ref, VideoFile video) {
    ref.read(processingStateProvider.notifier).processVideo(video);
  }

  void _resetVideo(WidgetRef ref, String videoId) {
    ref.read(processingStateProvider.notifier).resetVideoStatus(videoId);
  }
}

class VideoCard extends StatelessWidget {
  final VideoFile video;
  final bool isCompleted;
  final bool hasError;
  final VoidCallback onProcess;
  final VoidCallback onReset;

  const VideoCard({
    super.key,
    required this.video,
    required this.isCompleted,
    required this.hasError,
    required this.onProcess,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatusIcon(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            video.fileSizeFormatted,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (video.duration != null) ...[
                            const Text(' • '),
                            Text(
                              video.durationFormatted,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                _buildActionButton(context),
              ],
            ),
            if (_shouldShowProgress()) ...[
              const SizedBox(height: 12),
              _buildProgressSection(context),
            ],
            if (video.highlights.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildHighlightsSection(context),
            ],
            if (hasError && video.errorMessage != null) ...[
              const SizedBox(height: 12),
              _buildErrorSection(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(BuildContext context) {
    IconData iconData;
    Color? color;

    switch (video.status) {
      case VideoProcessingStatus.pending:
        iconData = Icons.video_file;
        break;
      case VideoProcessingStatus.analyzing:
        iconData = Icons.analytics;
        color = Theme.of(context).colorScheme.primary;
        break;
      case VideoProcessingStatus.extractingHighlights:
        iconData = Icons.content_cut;
        color = Theme.of(context).colorScheme.primary;
        break;
      case VideoProcessingStatus.rendering:
        iconData = Icons.movie_creation;
        color = Theme.of(context).colorScheme.primary;
        break;
      case VideoProcessingStatus.completed:
        iconData = Icons.check_circle;
        color = Theme.of(context).colorScheme.primary;
        break;
      case VideoProcessingStatus.error:
        iconData = Icons.error;
        color = Theme.of(context).colorScheme.error;
        break;
    }

    return Icon(iconData, color: color, size: 24);
  }

  Widget _buildActionButton(BuildContext context) {
    if (video.status == VideoProcessingStatus.pending) {
      return FilledButton.icon(
        onPressed: onProcess,
        icon: const Icon(Icons.play_arrow, size: 18),
        label: const Text('Elabora'),
      );
    } else if (isCompleted || hasError) {
      return OutlinedButton.icon(
        onPressed: onReset,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Reset'),
      );
    } else {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
  }

  bool _shouldShowProgress() {
    return video.status != VideoProcessingStatus.pending &&
           video.status != VideoProcessingStatus.completed &&
           video.status != VideoProcessingStatus.error;
  }

  Widget _buildProgressSection(BuildContext context) {
    String statusText;
    switch (video.status) {
      case VideoProcessingStatus.analyzing:
        statusText = 'Analisi video in corso...';
        break;
      case VideoProcessingStatus.extractingHighlights:
        statusText = 'Estrazione highlights...';
        break;
      case VideoProcessingStatus.rendering:
        statusText = 'Rendering video finale...';
        break;
      default:
        statusText = 'Elaborazione...';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              statusText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '${(video.progress * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearPercentIndicator(
          padding: EdgeInsets.zero,
          lineHeight: 6,
          percent: video.progress.clamp(0.0, 1.0),
          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
          progressColor: Theme.of(context).colorScheme.primary,
          animation: true,
          animationDuration: 200,
        ),
      ],
    );
  }

  Widget _buildHighlightsSection(BuildContext context) {
    final totalDuration = video.highlights.fold<Duration>(
      Duration.zero,
      (sum, segment) => sum + segment.duration,
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.highlight,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                '${video.highlights.length} highlights trovati',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const Spacer(),
              Text(
                'Durata totale: ${_formatDuration(totalDuration)}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: video.highlights.take(5).map((segment) {
              return Chip(
                label: Text(
                  '${segment.startTimeFormatted} (${segment.durationFormatted})',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              );
            }).toList(),
          ),
          if (video.highlights.length > 5) ...[
            const SizedBox(height: 4),
            Text(
              '... e altri ${video.highlights.length - 5} segmenti',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              video.errorMessage!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
