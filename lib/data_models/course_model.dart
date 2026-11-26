import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

// Will assigns a calendar color based on the course's SQLite ID
Color codeToColor(int? courseId) {
  if (courseId == null) return Colors.blue;
  const palette = [
    Colors.red,
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.purple,
  ];
  return palette[courseId % palette.length];
}

// One assessment in a course (assignment, quiz, midterm...)
class Assessment {
  int? id; //SQLite primary key
  int? courseId; //SQLite foreign key that is linking back to Course.id
  String code; //Course code for example CIS*4030
  String name;
  double weight; //% of final grade, e.g. 20 = 20%
  double? grade; //% scored, null = not graded yet
  DateTime? dueDate; //null = no due date given
  String status; //'Not submitted', 'Submitted', 'Complete'

  Assessment({
    this.id,
    this.courseId,
    this.code = '',
    required this.name,
    required this.weight,
    this.grade,
    this.dueDate,
    this.status = 'Not submitted',
  });

  //Converts the Assessment into a Syncfusion Calendar AssessmentAppointment for compatiability
  AssessmentAppointment toAppointment({
    String? fallbackCode,
    Color courseColor = Colors.blue,
  }) {
    final activeCode = code.isNotEmpty ? code : (fallbackCode ?? '');
    final due = dueDate ?? DateTime.now();
    final start = DateTime(due.year, due.month, due.day, 22, 59, 59);
    final end = DateTime(due.year, due.month, due.day, 23, 59, 59);

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final formattedDate = dueDate != null
        ? '${months[dueDate!.month - 1]} ${dueDate!.day}, ${dueDate!.year}'
        : 'No due date';

    return AssessmentAppointment(
      startTime: start,
      endTime: end,
      subject: ' $activeCode $name',
      color: courseColor,
      course: activeCode,
      assignmentName: name,
      dueDate: formattedDate,
      grade: grade != null ? grade!.toStringAsFixed(0) : 'Pending',
      status: grade != null ? 'Complete' : status,
      weight: '${weight.toStringAsFixed(0)}%',
    );
  }
}

// A course and its assessments
class Course {
  int? id; //SQLite primary key
  String code;
  String name;
  String semester; //For example F26, empty if it is not provided
  Color color; //Course color for calendar & UI cards
  List<Assessment> assessments;

  Course({
    this.id,
    required this.code,
    required this.name,
    this.semester = '',
    Color? color,
    required this.assessments,
  }) : color = color ?? codeToColor(id) {
    //Automatically sync course code down to any assessments that don't have it set yet
    for (final a in assessments) {
      if (a.code.isEmpty && code.isNotEmpty) {
        a.code = code;
      }
    }
  }

  //Generates a syncfusion Calendar appointments for all the assessments in this current course that have a due date
  List<AssessmentAppointment> get appointments {
    return assessments
        .where((a) => a.dueDate != null)
        .map((a) => a.toAppointment(fallbackCode: code, courseColor: color))
        .toList();
  }

  //The total weight of assessments that have a grade for example 35 = 35% done
  double get weightCompleted {
    double total = 0;
    for (final a in assessments) {
      if (a.grade != null) total += a.weight;
    }
    return total;
  }

  //The weighted average of graded assessments only
  double? get currentGrade {
    double earned = 0;
    double gradedWeight = 0;

    for (final a in assessments) {
      if (a.grade != null) {
        earned += a.grade! * a.weight;
        gradedWeight += a.weight;
      }
    }

    if (gradedWeight == 0) return null; //Means nothing graded yet
    return earned / gradedWeight;
  }
}

//Syncfusion for calendar appointment wrapper
class AssessmentAppointment extends Appointment {
  String course;
  String assignmentName;
  String dueDate;
  String weight;
  String grade;
  String status;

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

//Helper fucntion to help convert a list of Courses from SQLite or memory into Calendar appointments
List<AssessmentAppointment> getAppointmentsFromCourses(List<Course> courses) {
  return courses.expand((course) => course.appointments).toList();
}

// //uses the course code to assign a different colour to an assessment using the course code
// Color codeToColor(int? courseId) {
//   if (courseId == null) {
//     return Colors.red;
//   }
//   int colorCode = courseId % 5;
//   Color appointmentColor = Colors.red;

//   switch (colorCode) {
//     case 0:
//       appointmentColor = Colors.red;
//       break;
//     case 1:
//       appointmentColor = Colors.blue;
//       break;
//     case 2:
//       appointmentColor = Colors.orange;
//       break;

//     case 3:
//       appointmentColor = Colors.green;
//       break;
//     case 4:
//       appointmentColor = Colors.purple;
//       break;
//   }

//   return appointmentColor;
// }

// //Helper fucntion to help convert a list of Courses from SQLite or memory into Calendar appointments
// List<AssessmentAppointment> getAppointmentsFromCourses(List<Course> courses) {
//   return courses.expand((course) => course.appointments).toList();
// }

// //Loads appointments into a list to be called by the sfcalendar widget - uses sqflight database
// Future<List<AssessmentAppointment>> getCourseData() async {
//   //call the instance of the database and get all the assessments
//   final assessmentsDb = await DatabaseService.instance.getAllAssessments();

//   //list to store appointments in
//   List<AssessmentAppointment> assessments = <AssessmentAppointment>[];
//   for (final assessment in assessmentsDb!) {
//     //if there is no dueDate in the db then do not add it to the calendar
//     if (assessment.dueDate == null) {
//       continue;
//     }
//     assessments.add(
//       AssessmentAppointment(
//         subject: '${assessment.code} ${assessment.name}',
//         startTime: DateTime(
//           assessment.dueDate!.year,
//           assessment.dueDate!.month,
//           assessment.dueDate!.day,
//           22,
//           59,
//           59,
//         ),
//         endTime: DateTime(
//           assessment.dueDate!.year,
//           assessment.dueDate!.month,
//           assessment.dueDate!.day,
//           23,
//           59,
//           59,
//         ),
//         color: codeToColor(
//           await DatabaseService.instance.getCourseFromAssessment(
//             assessment.code,
//           ),
//         ),
//         course: assessment.code,
//         assignmentName: assessment.name,
//         dueDate: DateFormat('MMM d, yyyy').format(assessment.dueDate!),
//         grade: assessment.grade?.toString() ?? 'Pending',
//         status: assessment.status,
//         weight: '${assessment.weight}%',
//       ),
//     );
//   }
//   return assessments;
// }
