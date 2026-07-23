import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'ui/theme.dart';
import 'ui/screens/demo_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    const ProviderScope(
      child: ChartwrightApp(),
    ),
  );
}

class ChartwrightApp extends StatelessWidget {
  const ChartwrightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chartwright',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light, // Forced light mode for newspaper look
      home: const DemoScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ChartwrightHome extends StatelessWidget {
  const ChartwrightHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chartwright'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt, size: 64),
            const SizedBox(height: 16),
            Text(
              'Capture Data',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Point your camera at a table or import a file.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Implement camera ingest
              },
              icon: const Icon(Icons.camera),
              label: const Text('Scan Table'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: Implement Excel/PDF ingest
              },
              icon: const Icon(Icons.insert_drive_file),
              label: const Text('Import File'),
            ),
          ],
        ),
      ),
    );
  }
}
