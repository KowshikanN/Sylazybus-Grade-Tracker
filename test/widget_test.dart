//import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

//import 'package:sylazybus/main.dart';
//import 'package:sylazybus/screens/grade_tracker/grade_tracker.dart';

void main() {
  test('Test', () {
    expect(1 + 1, 2);
  });

  /*
  testWidgets('Root navigation shell loads and switches tabs correctly', (
    WidgetTester tester,
  ) async {
    // Pumps the root application widget into the test tester environment
    //await tester.pumpWidget(const SylazybusPlannerApp());
    await tester.pumpAndSettle();

    // Verifies the initial state defaults to the Scan tab
    expect(find.text('Upload Course Outline'), findsOneWidget);
    // expect(find.text('Document OCR & Upload'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    // Simulates a tap the 'Grades' navigation destination
    final gradesTab = find.text('Grades');
    expect(gradesTab, findsOneWidget);
    await tester.tap(gradesTab);
    await tester.pumpAndSettle();

    // Verifies the AppBar header and screen content switched to Grades
    expect(find.text('Enrolled Courses & Grades'), findsOneWidget);
    expect(find.byType(GradeTrackerUI), findsOneWidget);

    // Simulates a tap the 'Calendar' navigation destination
    final calendarTab = find.text('Calendar');
    expect(calendarTab, findsOneWidget);
    await tester.tap(calendarTab);
    await tester.pumpAndSettle();

    // Verifies the AppBar header and screen content switched to Calendar
    expect(find.text('Course Milestones & Schedule'), findsOneWidget);
    //expect(find.text('Calendar & Deadlines'), findsOneWidget);
    
  });
  */
}
