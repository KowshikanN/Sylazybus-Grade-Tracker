import 'package:flutter/material.dart';

//import for the Calendar
import 'package:syncfusion_flutter_calendar/calendar.dart';

import 'assessment_popup.dart';
import 'upcoming_screen.dart';
// import '../../data_models/appointment_structure.dart';
import '../../data_models/course_model.dart';
import 'export_screen.dart';
import '../../services/database_service.dart';

//StatefulWidget for the Calendar UI Screen
class CalendarUI extends StatefulWidget {
  const CalendarUI({super.key});
  @override
  State<CalendarUI> createState() => CalendarUIState();
}

//Class to generate a dataSource for the calendar
class _CourseDataSource extends CalendarDataSource {
  _CourseDataSource(List<Appointment> source) {
    appointments = source;
  }
}

//Manage the drop downs and views within the _CalendarUIState class.
class CalendarUIState extends State<CalendarUI> {
  //Default the calendar to the monthly view
  CalendarView selectedView = CalendarView.month;
  //Created to know what view we are in
  CalendarController viewController = CalendarController();

  //list of appointments
  List<AssessmentAppointment> appointments = [];

  //initializes the calendar with assessments
  @override
  void initState() {
    super.initState();
    loadAssessmentData();
  }

  // Loads the courses from SQLite and then converts them into Syncfusion calendar appointments
  Future<void> loadAssessmentData() async {
    final courses = await DatabaseService.instance.getCourses();
    final assessmentData = getAppointmentsFromCourses(courses);
    if (!mounted) return;
    setState(() {
      appointments = assessmentData;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          //row to store the output and the notifications.
          Row(
            //spaces the export and notification button
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              //Export button
              TextButton(
                onPressed: () {
                  //TODO: Implement a way to export the calendar to google calendar
                  exportPopup(context);
                },
                child: const Text('Export'),
              ),
              //Notification Button
              IconButton(
                onPressed: () {
                  upcomingScreen(context, List.of(appointments));
                },
                icon: const Icon(Icons.notification_important),
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          //sfCalendar API
          Expanded(
            child: SfCalendar(
              controller: viewController,
              //default to monthly view based on set variable
              view: selectedView,
              //built-in navigation
              showNavigationArrow: true,
              showDatePickerButton: true,
              allowedViews: const [
                CalendarView.month,
                CalendarView.week,
                CalendarView.day,
              ],
              //loads the data from the list into appointments
              dataSource: _CourseDataSource(appointments),

              //setting while in the month view
              monthViewSettings: const MonthViewSettings(
                appointmentDisplayMode: MonthAppointmentDisplayMode.indicator,
                showAgenda: true,
                appointmentDisplayCount: 5,
              ),

              //on tap allows popups to occur when the appointment item is clicked
              onTap: (CalendarTapDetails assessmentDetails) {
                //If the appointment item is not null or empty and not in month view show popup
                if (assessmentDetails.appointments != null &&
                    assessmentDetails.appointments!.isNotEmpty &&
                    viewController.view != CalendarView.month) {
                  AssessmentAppointment assessment =
                      assessmentDetails.appointments!.first;
                  assessmentPopup(context, assessment);

                  //else if it is in monthview then only allow the agenda item to trigger the popup not the month cell
                } else if (assessmentDetails.appointments != null &&
                    assessmentDetails.appointments!.isNotEmpty &&
                    assessmentDetails.targetElement ==
                        CalendarElement.appointment) {
                  AssessmentAppointment assessment =
                      assessmentDetails.appointments!.first;
                  assessmentPopup(context, assessment);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
