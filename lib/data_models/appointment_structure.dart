export 'course_model.dart';

// import 'package:flutter/material.dart';
// import 'package:syncfusion_flutter_calendar/calendar.dart';

// //Class to extend the appointment class that allows fields such as course, assignment name, due date, weight, grade, and status to be stored in an appointment object
// class AssessmentAppointment extends Appointment {
//   //variables we want to store in the AssessmentAppointment
//   String course;
//   String assignmentName;
//   String dueDate;
//   String weight;
//   String grade;
//   String status;

//   //define what is in the appointment
//   AssessmentAppointment({
//     required super.subject,
//     required super.startTime,
//     required super.endTime,
//     required super.color,
//     required this.course,
//     required this.assignmentName,
//     required this.dueDate,
//     required this.grade,
//     required this.status,
//     required this.weight,
//   });
// }

// //TODO find a way to link the information presented to the database, also needs to by dynamic if they end up changing info

// //Stores the coarse data (temporary)
// List<AssessmentAppointment> getCourseData() {
//   //Create a list of appointments caleed assignements and set it to an empty array
//   List<AssessmentAppointment> assessments = <AssessmentAppointment>[];

//   //add an object to the assignments list of type AssessmentAppointment
//   //Curently static info, need to loop this in with the database
//   assessments.add(
//     AssessmentAppointment(
//       //info that is shown on the calendar
//       startTime: DateTime(2026, 10, 05, 22, 59, 59),
//       endTime: DateTime(2026, 10, 05, 23, 59, 59),
//       subject: ' CIS*4030 A1',
//       color: Colors.red,
//       //info that is stored in the object (usefull when we click on it and want to see the info)
//       course: 'CIS*4030',
//       assignmentName: 'A1',
//       dueDate: 'Oct 10, 2026',
//       grade: '80',
//       status: 'Submitted',
//       weight: "20%",
//     ),
//   );

//   assessments.add(
//     AssessmentAppointment(
//       startTime: DateTime(2026, 10, 22, 11, 30, 00),
//       endTime: DateTime(2026, 10, 22, 12, 30, 00),
//       subject: ' CIS*4030 Midterm',
//       color: Colors.red,
//       course: 'CIS*4030',
//       assignmentName: 'Midterm',
//       dueDate: 'Oct 22, 2026',
//       grade: '70',
//       status: 'Complete',
//       weight: "30%",
//     ),
//   );
//   assessments.add(
//     AssessmentAppointment(
//       startTime: DateTime(2026, 12, 12, 12, 00, 00),
//       endTime: DateTime(2026, 12, 12, 14, 00, 00),
//       subject: ' CIS*4030 Final',
//       color: Colors.red,
//       course: 'CIS*4030',
//       assignmentName: 'Final',
//       dueDate: 'Dec 10, 2026',
//       grade: 'Pending',
//       status: 'Not submitted',
//       weight: "50%",
//     ),
//   );
//   assessments.add(
//     AssessmentAppointment(
//       startTime: DateTime(2026, 11, 12, 22, 59, 59),
//       endTime: DateTime(2026, 11, 12, 23, 59, 59),
//       subject: ' CIS*4150 Quiz 1',
//       color: Colors.green,
//       course: 'CIS*4150',
//       assignmentName: 'Quiz 1',
//       dueDate: 'Nov 12, 2026',
//       grade: 'Pending',
//       status: 'Not submitted',
//       weight: "100%",
//     ),
//   );

//   assessments.add(
//     AssessmentAppointment(
//       startTime: DateTime(2026, 11, 12, 22, 59, 59),
//       endTime: DateTime(2026, 11, 12, 23, 59, 59),
//       subject: ' CIS*4300 Survey',
//       color: Colors.orange,
//       course: 'CIS*4300',
//       assignmentName: 'Survey',
//       dueDate: 'Nov 12, 2026',
//       grade: 'Pending',
//       status: 'Not submitted',
//       weight: "100%",
//     ),
//   );

//   assessments.add(
//     AssessmentAppointment(
//       startTime: DateTime(2026, 11, 12, 22, 59, 59),
//       endTime: DateTime(2026, 11, 12, 23, 59, 59),
//       subject: ' CIS*1200 Midterm 1',
//       color: Colors.purple,
//       course: 'CIS*1200',
//       assignmentName: 'Midterm 1',
//       dueDate: 'Nov 12, 2026',
//       grade: 'Pending',
//       status: 'Not submitted',
//       weight: "50%%",
//     ),
//   );

//   assessments.add(
//     AssessmentAppointment(
//       startTime: DateTime(2026, 11, 12, 12, 59, 59),
//       endTime: DateTime(2026, 11, 12, 12, 59, 59),
//       subject: ' CIS*1200 Midterm 2',
//       color: Colors.purple,
//       course: 'CIS*1200',
//       assignmentName: 'Midterm 2',
//       dueDate: 'Nov 12, 2026',
//       grade: 'Pending',
//       status: 'Not submitted',
//       weight: "50%",
//     ),
//   );
//   return assessments;
// }
