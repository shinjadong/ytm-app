import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/youtube_api.dart';
import '../../core/providers/download_queue_provider.dart';
import '../download/download_screen.dart';
import '../player/player_screen.dart';
import '../settings/settings_screen.dart';
import '../search/search_screen.dart';
import 'widgets/recent_downloads.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  final _urlController = TextEditingController();
  final _youtubeApi = YouTubeApi();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final downloadCount = ref.watch(downloadQueueCountProvider);

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildHomeTab(),
            const DownloadScreen(),
            const PlayerScreen(),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: downloadCount > 0,
              label: Text('$downloadCount'),
              child: const Icon(Icons.download_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: downloadCount > 0,
              label: Text('$downloadCount'),
              child: const Icon(Icons.download),
            ),
            label: 'Downloads',
          ),
          const NavigationDestination(
            icon: Icon(Icons.play_circle_outline),
            selectedIcon: Icon(Icons.play_circle),
            label: 'Player',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo & Title
          Row(
            children: [
              Icon(
                Icons.music_note,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'YTM',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // URL Input
          TextField(
            controller: _urlController,
            decoration: InputDecoration(
              hintText: 'Paste YouTube URL...',
              prefixIcon: const Icon(Icons.link),
              suffixIcon: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.download),
                      onPressed: _handleDownload,
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
            ),
            onSubmitted: (_) => _handleDownload(),
          ),
          const SizedBox(height: 16),

          // Search
          TextField(
            decoration: InputDecoration(
              hintText: 'Search YouTube...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
            ),
            onSubmitted: _handleSearch,
          ),
          const SizedBox(height: 24),

          // Recent Downloads
          Text(
            'Recent Downloads',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          const Expanded(
            child: RecentDownloads(),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDownload() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    // Validate YouTube URL
    if (!_isValidYoutubeUrl(url)) {
      _showSnackBar('Please enter a valid YouTube URL');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final track = await _youtubeApi.getVideoInfo(url);
      ref.read(downloadQueueProvider.notifier).addToQueue(track);

      _urlController.clear();
      _showSnackBar('Added to download queue: ${track.title}');

      // Switch to downloads tab
      setState(() => _currentIndex = 1);
    } catch (e) {
      _showSnackBar('Failed to get video info: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _handleSearch(String query) {
    if (query.trim().isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchScreen(query: query),
      ),
    );
  }

  bool _isValidYoutubeUrl(String url) {
    final patterns = [
      RegExp(r'youtube\.com/watch\?v='),
      RegExp(r'youtu\.be/'),
      RegExp(r'youtube\.com/shorts/'),
      RegExp(r'music\.youtube\.com/watch\?v='),
    ];
    return patterns.any((pattern) => pattern.hasMatch(url));
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    _youtubeApi.dispose();
    super.dispose();
  }
}
