import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const Hw42App());
}

class Hw42App extends StatelessWidget {
  const Hw42App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'hw42 Notes',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF0F766E)),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _request(BuildContext context, Permission p, String rationale) async {
    // Show rationale before the OS prompt — Play policy requires it.
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Before we ask…'),
        content: Text(rationale),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return;

    final status = await p.request();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${p.toString().split('.').last}: $status')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('hw42 Notes')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Release prep demo',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap a button to exercise the permission prompt (rationale first, then OS dialog).',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Request camera'),
              onPressed: () => _request(
                context,
                Permission.camera,
                'Camera is used only when you attach a photo to a note. '
                'Photos stay on your device.',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Request photos'),
              onPressed: () => _request(
                context,
                Permission.photos,
                'We read images from your gallery only when you attach them '
                'to a note.',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.notifications_outlined),
              label: const Text('Request notifications'),
              onPressed: () => _request(
                context,
                Permission.notification,
                'Notifications remind you about pinned notes. You can disable '
                'them anytime in Settings.',
              ),
            ),
            const Spacer(),
            const SelectableText(
              'Build info:\n'
              '• applicationId: kz.samarkhan.hw42\n'
              '• versionName / versionCode — pubspec `version:`\n'
              '• signing — android/key.properties (excluded from git)',
              style: TextStyle(fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
