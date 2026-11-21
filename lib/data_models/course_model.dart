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
}
