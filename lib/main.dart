import 'package:flutter/material.dart';

import 'theme/application_theme.dart';

// scaffold screen import
import 'screens/main_scaffold.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
