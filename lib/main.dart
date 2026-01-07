import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/models/track.dart';
import 'core/models/track.g.dart';
import 'core/providers/tracks_provider.dart';
import 'core/providers/settings_provider.dart';
import 'features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(TrackAdapter());
  Hive.registerAdapter(DownloadStatusAdapter());
  Hive.registerAdapter(DurationAdapter());

  // Open boxes
  final tracksBox = await Hive.openBox<Track>('tracks');
  final settingsBox = await Hive.openBox('settings');

  runApp(
    ProviderScope(
      overrides: [
        tracksBoxProvider.overrideWithValue(tracksBox),
        settingsBoxProvider.overrideWithValue(settingsBox),
      ],
      child: const YTMApp(),
    ),
  );
}

class YTMApp extends StatelessWidget {
  const YTMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YTM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
