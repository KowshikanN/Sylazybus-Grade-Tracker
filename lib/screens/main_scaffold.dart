import 'package:flutter/material.dart';

// Helper class to keep the tab data together
class _NavDestinationItem {
  final String navLabel; // Label shown under the icon
  final String headerTitle; // Title shown in the top AppBar
  final IconData outlineIcon; // Inactive icon
  final IconData activeIcon; // Selected icon
  final Widget view;

  const _NavDestinationItem({
    required this.navLabel,
    required this.headerTitle,
    required this.outlineIcon,
    required this.activeIcon,
    required this.view,
  });
}

// Main shell holding the persistent bottom nav bar
class AppNavigationShell extends StatefulWidget {
  const AppNavigationShell({super.key});

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell> {
  // 0 = Scan, 1 = Grades, 2 = Calendar
  int _activeTabIndex = 0;

  // List of the 3 tabs
  late final List<_NavDestinationItem> _tabDestinations = [
    // Scanner
    const _NavDestinationItem(
      navLabel: 'Scan',
      headerTitle: 'Upload Course Outline',
      outlineIcon: Icons.document_scanner_outlined,
      activeIcon: Icons.document_scanner,
      // TODO: Replace with scanner once completed
      view: Center(
        child: Text('Document OCR & Upload', style: TextStyle(fontSize: 15)),
      ),
    ),

    // Grade Tracker
    const _NavDestinationItem(
      navLabel: 'Grades',
      headerTitle: 'Enrolled Courses & Grades',
      outlineIcon: Icons.analytics_outlined,
      activeIcon: Icons.analytics,
      // TODO: Replace with grade tracker once completed
      view: Center(
        child: Text('Courses & Grade Tracker', style: TextStyle(fontSize: 15)),
      ),
    ),

    // Calendar
    const _NavDestinationItem(
      navLabel: 'Calendar',
      headerTitle: 'Course Milestones & Schedule',
      outlineIcon: Icons.event_note_outlined,
      activeIcon: Icons.event_note,
      // TODO: Replace with calendar once completed
      view: Center(
        child: Text('Calendar & Deadlines', style: TextStyle(fontSize: 15)),
      ),
    ),
  ];

  // Updates the current tab when user taps on one of the icons
  void _onTabSelected(int index) {
    if (_activeTabIndex == index) return;
    setState(() {
      _activeTabIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = _tabDestinations[_activeTabIndex];

    return Scaffold(
      // AppBar title updates when a tab is selected
      appBar: AppBar(title: Text(currentTab.headerTitle)),

      // Makes sure to keep all of the tabs alive in memory so state isn't lost when it is switched
      body: IndexedStack(
        index: _activeTabIndex,
        children: _tabDestinations.map((tab) => tab.view).toList(),
      ),

      // Material 3 styled bottom nav bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: _activeTabIndex,
        onDestinationSelected: _onTabSelected,
        destinations: _tabDestinations.map((tab) {
          return NavigationDestination(
            icon: Icon(tab.outlineIcon),
            selectedIcon: Icon(tab.activeIcon),
            label: tab.navLabel,
          );
        }).toList(),
      ),
    );
  }
}
