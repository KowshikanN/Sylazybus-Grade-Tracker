import 'package:flutter/material.dart';

//import for the Calendar
import 'package:syncfusion_flutter_calendar/calendar.dart';

//StatefulWidget for the Calendar UI Screen
class CalendarUI extends StatefulWidget {
  const CalendarUI({super.key});
  @override
  State<CalendarUI> createState() => _CalendarUIState();
}

//Class to generate a dataSource for the calendar
class _CourseDataSource extends CalendarDataSource {
  _CourseDataSource(List<Appointment> source) {
    appointments = source;
  }
}

//Stores the coarse data (temporary)
List<Appointment> getCourseData() {
  //Create a list of appointments caleed assignements and set it to an empty array
  List<Appointment> assessments = <Appointment>[];


  //add an object to the assignments list

  //Curently static info, need to loop this in with the database
  assessments.add(
    Appointment(
      startTime: DateTime(2026, 11, 08, 22, 59, 59),
      endTime: DateTime(2026, 11, 08, 23, 59, 59),
      subject: ' CIS*4030 A1',
      color: Colors.blue,
    ),
  );

  assessments.add(
    Appointment(
      startTime: DateTime(2026, 11, 08, 22, 59, 59),
      endTime: DateTime(2026, 11, 08, 23, 59, 59),
      subject: ' CIS*4150 A1',
      color: Colors.red,
    ),
  );
  return assessments;
}


//Manage the drop downs and views within the _CalendarUIState class.
class _CalendarUIState extends State<CalendarUI> {
  //Default the calendar to the monthly view
  CalendarView selectedView = CalendarView.month;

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
                },
                child: const Text('Export'),
              ),
              //Notification Button
              IconButton(
                onPressed: () {
                  //TODO: Implement a notifications page
                },
                icon: const Icon(Icons.notification_important),
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          //sfCalendar API
          Expanded(
            child: SfCalendar(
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
              dataSource: _CourseDataSource(getCourseData()),
              monthViewSettings: const MonthViewSettings(
                appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

