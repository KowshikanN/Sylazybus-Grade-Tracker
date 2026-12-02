import 'package:flutter/material.dart';

import 'services/notification_service.dart';
import 'theme/application_theme.dart';

// scaffold screen import
import 'screens/main_scaffold.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set up notifications + ask permission, then schedule from the DB
  await NotificationService.instance.init();
  NotificationService.instance
      .syncNotifications(); // no await, don't slow startup

  // // TEMPORARY TEST: remove after it works
  // NotificationService.instance.testReminder(seconds: 10);

  runApp(const SylazybusPlannerApp());
}

class SylazybusPlannerApp extends StatelessWidget {
  const SylazybusPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sylazybus',
      // Hide the debugger banner
      debugShowCheckedModeBanner: false,
      // Applies custom theme imported from SylazyTheme
      theme: SylazyTheme.buildDarkTheme(),
      // First page seen on app launch
      home: const AppNavigationShell(),
    );
  }
}
