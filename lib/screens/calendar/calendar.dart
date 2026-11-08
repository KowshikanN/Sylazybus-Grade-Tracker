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

//Class to extend the appointment class that allows fields such as course, assignment name, due date, weight, grade, and status to be stored in an appointment object
class AssessmentAppointment extends Appointment {
  //variables we want to store in the AssessmentAppointment
  String course;
  String assignmentName;
  String dueDate;
  String weight;
  String grade;
  String status;

  //define what is in the appointment
  AssessmentAppointment({
    required super.subject,
    required super.startTime,
    required super.endTime,
    required super.color,
    required this.course,
    required this.assignmentName,
    required this.dueDate,
    required this.grade,
    required this.status,
    required this.weight,
  });
}

//TODO find a way to link the information presented to the database, also needs to by dynamic if they end up changing info

//Stores the coarse data (temporary)
List<AssessmentAppointment> getCourseData() {
  //Create a list of appointments caleed assignements and set it to an empty array
  List<AssessmentAppointment> assessments = <AssessmentAppointment>[];

  //add an object to the assignments list of type AssessmentAppointment
  //Curently static info, need to loop this in with the database
  assessments.add(
    AssessmentAppointment(
      //info that is shown on the calendar
      startTime: DateTime(2026, 11, 08, 22, 59, 59),
      endTime: DateTime(2026, 11, 08, 23, 59, 59),
      subject: ' CIS*4030 A1',
      color: Colors.blue,
      //info that is stored in the object (usefull when we click on it and want to see the info)
      course: 'CIS*4030',
      assignmentName: 'A1',
      dueDate: 'Nov 8, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: "5%",
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 08, 22, 59, 59),
      endTime: DateTime(2026, 11, 08, 23, 59, 59),
      subject: ' CIS*1200 Report',
      color: Colors.red,
      course: 'CIS*1200',
      assignmentName: 'Report',
      dueDate: 'Nov 8, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: "99%",
    ),
  );
  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 08, 22, 59, 59),
      endTime: DateTime(2026, 11, 08, 23, 59, 59),
      subject: ' CIS*4150 Quiz 1',
      color: Colors.yellow,
      course: 'CIS*4150',
      assignmentName: 'Quiz 1',
      dueDate: 'Nov 8, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: "1%",
    ),
  );
  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 08, 22, 59, 59),
      endTime: DateTime(2026, 11, 08, 23, 59, 59),
      subject: ' CIS*4000 Essay',
      color: Colors.green,
      course: 'CIS*4000',
      assignmentName: 'Essay',
      dueDate: 'Nov 8, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: "100%",
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 08, 22, 59, 59),
      endTime: DateTime(2026, 11, 08, 23, 59, 59),
      subject: ' CIS*4300 Survey',
      color: Colors.orange,
      course: 'CIS*4300',
      assignmentName: 'Survey',
      dueDate: 'Nov 8, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: "100%",
    ),
  );
  return assessments;
}

//loads the popup so we can call it in the sfCalander widget
void assessmentPopup(BuildContext context, AssessmentAppointment assessment) {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog.fullscreen(
        backgroundColor: Theme.of(context).colorScheme.shadow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //close button pops context when clicked
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
            //Assignment Name
            Text(assessment.assignmentName, style: TextStyle(fontSize: 24)),

            //box containing the text about the assignment, scrollable if the screen is too small
            SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      SizedBox(height: 20),
                      Row(
                        children: [Text('Course:  '), Text(assessment.course)],
                      ),
                      SizedBox(height: 20),
                      Row(
                        children: [
                          Text('Due Date:  '),
                          Text(assessment.dueDate),
                        ],
                      ),
                      SizedBox(height: 20),
                      Row(
                        children: [Text('Weight:  '), Text(assessment.weight)],
                      ),
                      SizedBox(height: 20),
                      Row(children: [Text('Grade:  '), Text(assessment.grade)]),
                      SizedBox(height: 20),
                      Row(
                        children: [Text('Status:  '), Text(assessment.status)],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

//loads the notification/upocoming page when the bell icon is clicked only shows events that are due within 24 hours
void upcomingScreen(
  BuildContext context,
  List<AssessmentAppointment> assessment,
) {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog.fullscreen(
        backgroundColor: Theme.of(context).colorScheme.shadow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //back  button pops context when clicked
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
            //Upcoming events text
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text('Upcoming Events', style: TextStyle(fontSize: 24)),
            ),

            //list of upcoming items - only shows list items that are due in the next 24 hours
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: ListView.builder(
                  itemCount: assessment.length,
                  itemBuilder: (context, index) {
                    //Filter to only show items due in the next 24 hours
                    if (assessment[index].endTime
                            .difference(DateTime.now())
                            .inHours <=
                        24) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: Center(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              color: Theme.of(context).colorScheme.primary,
                              child: Column(
                                children: [
                                  Text(assessment[index].assignmentName),
                                  Text(
                                    'Due in ${assessment[index].endTime.difference(DateTime.now()).inHours} hours',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    else{
                      return SizedBox( width: double.infinity);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

//Manage the drop downs and views within the _CalendarUIState class.
class _CalendarUIState extends State<CalendarUI> {
  //Default the calendar to the monthly view
  CalendarView selectedView = CalendarView.month;
  //Created to know what view we are in
  CalendarController viewController = CalendarController();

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
                  upcomingScreen(context, getCourseData());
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
              dataSource: _CourseDataSource(getCourseData()),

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
