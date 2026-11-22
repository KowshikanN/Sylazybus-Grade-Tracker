import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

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
    this.color = Colors.blue,
    required this.assessments,
  }) {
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

//Temporary mock calendar data (kept this so existing calendar code continues working until SQLite is wired up)
List<AssessmentAppointment> getCourseData() {
  List<AssessmentAppointment> assessments = <AssessmentAppointment>[];

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 10, 05, 22, 59, 59),
      endTime: DateTime(2026, 10, 05, 23, 59, 59),
      subject: ' CIS*4030 A1',
      color: Colors.red,
      course: 'CIS*4030',
      assignmentName: 'A1',
      dueDate: 'Oct 10, 2026',
      grade: '80',
      status: 'Submitted',
      weight: '20%',
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 10, 22, 11, 30, 00),
      endTime: DateTime(2026, 10, 22, 12, 30, 00),
      subject: ' CIS*4030 Midterm',
      color: Colors.red,
      course: 'CIS*4030',
      assignmentName: 'Midterm',
      dueDate: 'Oct 22, 2026',
      grade: '70',
      status: 'Complete',
      weight: '30%',
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 12, 12, 12, 00, 00),
      endTime: DateTime(2026, 12, 12, 14, 00, 00),
      subject: ' CIS*4030 Final',
      color: Colors.red,
      course: 'CIS*4030',
      assignmentName: 'Final',
      dueDate: 'Dec 10, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: '50%',
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 12, 22, 59, 59),
      endTime: DateTime(2026, 11, 12, 23, 59, 59),
      subject: ' CIS*4150 Quiz 1',
      color: Colors.green,
      course: 'CIS*4150',
      assignmentName: 'Quiz 1',
      dueDate: 'Nov 12, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: '100%',
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 12, 22, 59, 59),
      endTime: DateTime(2026, 11, 12, 23, 59, 59),
      subject: ' CIS*4300 Survey',
      color: Colors.orange,
      course: 'CIS*4300',
      assignmentName: 'Survey',
      dueDate: 'Nov 12, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: '100%',
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 12, 22, 59, 59),
      endTime: DateTime(2026, 11, 12, 23, 59, 59),
      subject: ' CIS*1200 Midterm 1',
      color: Colors.purple,
      course: 'CIS*1200',
      assignmentName: 'Midterm 1',
      dueDate: 'Nov 12, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: '50%',
    ),
  );

  assessments.add(
    AssessmentAppointment(
      startTime: DateTime(2026, 11, 12, 12, 59, 59),
      endTime: DateTime(2026, 11, 12, 12, 59, 59),
      subject: ' CIS*1200 Midterm 2',
      color: Colors.purple,
      course: 'CIS*1200',
      assignmentName: 'Midterm 2',
      dueDate: 'Nov 12, 2026',
      grade: 'Pending',
      status: 'Not submitted',
      weight: '50%',
    ),
  );

  return assessments;
}
