import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeline_tile/timeline_tile.dart';
import '../providers/app_providers.dart';
import '../models/video_file.dart';

class ProcessingPanel extends ConsumerWidget {
  const ProcessingPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final processingState = ref.watch(processingStateProvider);

    if (!processingState.isProcessing && processingState.processingVideos.isEmpty) {
      return _buildEmptyState(context);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (processingState.isProcessing) ...[
            _buildCurrentProcessingHeader(context, processingState),
            const SizedBox(height: 24),
            _buildProcessingTimeline(context, processingState),
          ],
          if (processingState.processingVideos.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildProcessingHistory(context, processingState),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.movie_creation_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'Nessun processing in corso',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Seleziona un video dalla lista per iniziare l\'elaborazione',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentProcessingHeader(BuildContext context, ProcessingState state) {
    final currentVideo = state.currentProcessingId != null
        ? state.processingVideos[state.currentProcessingId]
        : null;

    if (currentVideo == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.play_circle_filled,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Elaborazione in corso',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      Text(
                        currentVideo.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(currentVideo.progress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: currentVideo.progress,
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessingTimeline(BuildContext context, ProcessingState state) {
    final currentVideo = state.currentProcessingId != null
        ? state.processingVideos[state.currentProcessingId]
        : null;

    if (currentVideo == null) return const SizedBox.shrink();

    final timelineSteps = _getTimelineSteps(currentVideo);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progresso dettagliato',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ...timelineSteps.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              final isLast = index == timelineSteps.length - 1;

              return TimelineTile(
                isFirst: index == 0,
                isLast: isLast,
                beforeLineStyle: LineStyle(
                  color: step.isCompleted
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outline,
                ),
                indicatorStyle: IndicatorStyle(
                  width: 24,
                  height: 24,
                  indicator: Container(
                    decoration: BoxDecoration(
                      color: step.isCompleted
                          ? Theme.of(context).colorScheme.primary
                          : step.isActive
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context).colorScheme.surfaceVariant,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      step.isCompleted
                          ? Icons.check
                          : step.isActive
                              ? Icons.more_horiz
                              : Icons.circle,
                      size: 12,
                      color: step.isCompleted
                          ? Theme.of(context).colorScheme.onPrimary
                          : step.isActive
                              ? Theme.of(context).colorScheme.onPrimaryContainer
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                endChild: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: step.isActive
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (step.highlights.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _buildStepHighlights(context, step.highlights),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStepHighlights(BuildContext context, List<VideoSegment> highlights) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${highlights.length} highlights trovati',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 2,
            children: highlights.take(3).map((segment) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${segment.startTimeFormatted} (${segment.durationFormatted})',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingHistory(BuildContext context, ProcessingState state) {
    final completedVideos = state.processingVideos.entries
        .where((entry) => state.completedVideos.contains(entry.key))
        .map((entry) => entry.value)
        .toList();

    final errorVideos = state.processingVideos.entries
        .where((entry) => state.errorVideos.contains(entry.key))
        .map((entry) => entry.value)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cronologia elaborazioni',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (completedVideos.isNotEmpty) ...[
          _buildHistorySection(
            context,
            'Completati',
            completedVideos,
            Icons.check_circle,
            Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
        ],
        if (errorVideos.isNotEmpty) ...[
          _buildHistorySection(
            context,
            'Errori',
            errorVideos,
            Icons.error,
            Theme.of(context).colorScheme.error,
          ),
        ],
      ],
    );
  }

  Widget _buildHistorySection(
    BuildContext context,
    String title,
    List<VideoFile> videos,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${videos.length}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...videos.map((video) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      video.name,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (video.highlights.isNotEmpty)
                    Text(
                      '${video.highlights.length} highlights',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  List<ProcessingStep> _getTimelineSteps(VideoFile video) {
    return [
      ProcessingStep(
        title: 'Analisi video',
        description: 'Lettura delle proprietà del video e preparazione',
        isCompleted: video.progress > 0.1,
        isActive: video.status == VideoProcessingStatus.analyzing,
      ),
      ProcessingStep(
        title: 'Estrazione highlights',
        description: 'Analisi del contenuto per identificare i momenti salienti',
        isCompleted: video.progress > 0.7,
        isActive: video.status == VideoProcessingStatus.extractingHighlights,
        highlights: video.highlights,
      ),
      ProcessingStep(
        title: 'Rendering finale',
        description: 'Creazione del video con gli highlights selezionati',
        isCompleted: video.status == VideoProcessingStatus.completed,
        isActive: video.status == VideoProcessingStatus.rendering,
      ),
    ];
  }
}

class ProcessingStep {
  final String title;
  final String description;
  final bool isCompleted;
  final bool isActive;
  final List<VideoSegment> highlights;

  ProcessingStep({
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.isActive,
    this.highlights = const [],
  });
}
