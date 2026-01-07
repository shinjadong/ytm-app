import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/services/download_service.dart';
import 'features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox('downloads');
  await Hive.openBox('settings');

  runApp(
    const ProviderScope(
      child: YTMApp(),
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
