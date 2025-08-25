import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_providers.dart';
import '../widgets/video_list_widget.dart';
import '../widgets/processing_panel.dart';
import '../widgets/settings_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Highlights Creator'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: _selectInputDirectory,
            tooltip: 'Seleziona cartella video',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => setState(() => _selectedIndex = 2),
            tooltip: 'Impostazioni',
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.video_library),
                label: Text('Video'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.edit_outlined),
                label: Text('Processing'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings),
                label: Text('Impostazioni'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: Column(
              children: [
                if (settings.inputDirectory.isEmpty)
                  _buildWelcomePanel()
                else
                  _buildDirectoryInfo(settings.inputDirectory),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: const [
                      VideoListWidget(),
                      ProcessingPanel(),
                      SettingsPanel(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePanel() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Benvenuto in Video Highlights Creator',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Seleziona una cartella contenente i tuoi video per iniziare a creare automaticamente degli highlights',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _selectInputDirectory,
            icon: const Icon(Icons.folder_open),
            label: const Text('Seleziona Cartella Video'),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectoryInfo(String path) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.folder,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cartella video:',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Text(
                  path,
                  style: Theme.of(context).textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _selectInputDirectory,
            icon: const Icon(Icons.edit),
            tooltip: 'Cambia cartella',
          ),
        ],
      ),
    );
  }

  Future<void> _selectInputDirectory() async {
    try {
      final result = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Seleziona la cartella contenente i video',
      );

      if (result != null) {
        ref.read(appSettingsProvider.notifier).updateInputDirectory(result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Errore nella selezione della cartella: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
