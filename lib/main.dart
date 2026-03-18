import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/checklist_provider.dart';
import 'screens/splash_screen.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.init();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ChecklistProvider(storage)..loadAll(),
      child: const TravelChecklistApp(),
    ),
  );
}

class TravelChecklistApp extends StatelessWidget {
  const TravelChecklistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Checklist',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
