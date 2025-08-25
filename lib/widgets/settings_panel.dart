import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_providers.dart';
import '../models/app_settings.dart';

class SettingsPanel extends ConsumerWidget {
  const SettingsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Impostazioni',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          _buildDirectoriesSection(context, ref, settings),
          const SizedBox(height: 24),
          _buildProcessingSection(context, ref, settings),
          const SizedBox(height: 24),
          _buildQualitySection(context, ref, settings),
          const SizedBox(height: 24),
          _buildAdvancedSection(context, ref, settings),
        ],
      ),
    );
  }

  Widget _buildDirectoriesSection(BuildContext context, WidgetRef ref, AppSettings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.folder,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Cartelle',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDirectoryField(
              context,
              'Cartella video di origine',
              settings.inputDirectory,
              'Seleziona la cartella contenente i video da elaborare',
              () => _selectInputDirectory(ref),
            ),
            const SizedBox(height: 12),
            _buildDirectoryField(
              context,
              'Cartella output highlights',
              settings.outputDirectory,
              'Seleziona dove salvare i video highlights generati',
              () => _selectOutputDirectory(ref),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectoryField(
    BuildContext context,
    String label,
    String path,
    String hint,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    path.isEmpty ? hint : path,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: path.isEmpty
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.folder_open,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingSection(BuildContext context, WidgetRef ref, AppSettings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.tune,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Elaborazione',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSliderSetting(
              context,
              'Soglia per highlights',
              'Sensibilità nel rilevamento dei momenti salienti',
              settings.highlightThreshold,
              0.3,
              1.0,
              (value) => ref.read(appSettingsProvider.notifier).updateSettings(
                settings.copyWith(highlightThreshold: value),
              ),
              (value) => '${(value * 100).toInt()}%',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildNumberSetting(
                    context,
                    'Durata min. (sec)',
                    settings.minHighlightDuration,
                    1,
                    30,
                    (value) => ref.read(appSettingsProvider.notifier).updateSettings(
                      settings.copyWith(minHighlightDuration: value),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildNumberSetting(
                    context,
                    'Durata max. (sec)',
                    settings.maxHighlightDuration,
                    10,
                    120,
                    (value) => ref.read(appSettingsProvider.notifier).updateSettings(
                      settings.copyWith(maxHighlightDuration: value),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQualitySection(BuildContext context, WidgetRef ref, AppSettings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.high_quality,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Qualità video',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: settings.videoQuality,
              decoration: const InputDecoration(
                labelText: 'Qualità output',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'low', child: Text('Bassa (più veloce)')),
                DropdownMenuItem(value: 'medium', child: Text('Media')),
                DropdownMenuItem(value: 'high', child: Text('Alta (più lenta)')),
                DropdownMenuItem(value: 'original', child: Text('Originale')),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(appSettingsProvider.notifier).updateSettings(
                    settings.copyWith(videoQuality: value),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedSection(BuildContext context, WidgetRef ref, AppSettings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.settings_applications,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Opzioni avanzate',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSwitchSetting(
              context,
              'Rilevamento movimento',
              'Identifica scene con movimento significativo',
              settings.enableMotionDetection,
              (value) => ref.read(appSettingsProvider.notifier).updateSettings(
                settings.copyWith(enableMotionDetection: value),
              ),
            ),
            _buildSwitchSetting(
              context,
              'Analisi audio',
              'Rileva picchi e variazioni audio interessanti',
              settings.enableAudioAnalysis,
              (value) => ref.read(appSettingsProvider.notifier).updateSettings(
                settings.copyWith(enableAudioAnalysis: value),
              ),
            ),
            _buildSwitchSetting(
              context,
              'Rilevamento volti',
              'Identifica scene con persone',
              settings.enableFaceDetection,
              (value) => ref.read(appSettingsProvider.notifier).updateSettings(
                settings.copyWith(enableFaceDetection: value),
              ),
            ),
            _buildSwitchSetting(
              context,
              'Elaborazione automatica',
              'Avvia automaticamente l\'elaborazione per nuovi video',
              settings.autoProcessNewVideos,
              (value) => ref.read(appSettingsProvider.notifier).updateSettings(
                settings.copyWith(autoProcessNewVideos: value),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderSetting(
    BuildContext context,
    String title,
    String description,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
    String Function(double) formatter,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelMedium),
            Text(formatter(value), style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        Text(
          description,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: 20,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildNumberSetting(
    BuildContext context,
    String label,
    int value,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: value.toString(),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: (text) {
            final newValue = int.tryParse(text);
            if (newValue != null && newValue >= min && newValue <= max) {
              onChanged(newValue);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSwitchSetting(
    BuildContext context,
    String title,
    String description,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Future<void> _selectInputDirectory(WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Seleziona cartella video',
      );

      if (result != null) {
        ref.read(appSettingsProvider.notifier).updateInputDirectory(result);
      }
    } catch (e) {
      // Gestione errore se necessario
    }
  }

  Future<void> _selectOutputDirectory(WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Seleziona cartella output',
      );

      if (result != null) {
        ref.read(appSettingsProvider.notifier).updateOutputDirectory(result);
      }
    } catch (e) {
      // Gestione errore se necessario
    }
  }
}
