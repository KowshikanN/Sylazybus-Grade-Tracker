import 'package:flutter/material.dart';
import 'package:sylazybus/screens/grade_tracker/grade_tracker.dart';
import 'calendar/calendar.dart';
import 'scanner/scanner_screen.dart';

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

  // A key that will do a SQLite reload when switching to the Calendar tab
  final GlobalKey<CalendarUIState> _calendarKey = GlobalKey<CalendarUIState>();

  // A key that will do a SQLite reload when switching to the Grade Tracker tab
  final GlobalKey<GradeTrackerUIState> _gradeKey =
      GlobalKey<GradeTrackerUIState>();

  // List of the 3 tabs
  late final List<_NavDestinationItem> _tabDestinations = [
    // Scanner
    const _NavDestinationItem(
      navLabel: 'Scan',
      headerTitle: 'Upload Course Outline',
      outlineIcon: Icons.document_scanner_outlined,
      activeIcon: Icons.document_scanner,
      view: ScannerScreen(),
    ),

    // Grade Tracker
    _NavDestinationItem(
      navLabel: 'Grades',
      headerTitle: 'Enrolled Courses & Grades',
      outlineIcon: Icons.analytics_outlined,
      activeIcon: Icons.analytics,
      view: GradeTrackerUI(key: _gradeKey),
    ),

    // Calendar
    _NavDestinationItem(
      navLabel: 'Calendar',
      headerTitle: 'Course Milestones & Schedule',
      outlineIcon: Icons.event_note_outlined,
      activeIcon: Icons.event_note,
      view: CalendarUI(key: _calendarKey),
    ),
  ];

  // Updates the current tab when user taps on one of the icons
  void _onTabSelected(int index) {
    if (_activeTabIndex == index) return;
    setState(() {
      _activeTabIndex = index;
    });

    // Reloads the courses from SQLite whenever the Grade Tracker tab is opened so it loads in any new courses that were added
    if (index == 1) {
      _gradeKey.currentState?.loadCourses();
    }

    // Reloads the calendar appointments from SQLite whenever the Calendar tab is opened so it loads in
    if (index == 2) {
      _calendarKey.currentState?.loadAssessmentData();
    }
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
