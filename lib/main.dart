import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

import 'rive_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Rive before the first graphic.
  await RiveNative.init();

  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: RiveSplash(
      initApp: (report) async {
        // Replace these with your real startup work.
        await loadConfig();
        report(0.4);
        await warmUpCache();
        report(0.8);
        await restoreSession();
        report(1.0);
      },
      nextScreen: (_) => const HomeScreen(),
    ),
  ));
}

// Placeholder startup tasks so the example runs. Replace with your own.
Future<void> loadConfig() => Future.delayed(const Duration(milliseconds: 600));
Future<void> warmUpCache() => Future.delayed(const Duration(milliseconds: 600));
Future<void> restoreSession() => Future.delayed(const Duration(milliseconds: 600));

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Home')),
    );
  }
}
