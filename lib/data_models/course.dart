export 'course_model.dart';

// // One assessment in a course (assignment, quiz, midterm...)
// class Assessment {
//   String name;
//   double weight; // % of final grade, e.g. 20 = 20%
//   double? grade; // % scored, null = not graded yet
//   DateTime? dueDate; // null = no due date given

//   Assessment({
//     required this.name,
//     required this.weight,
//     this.grade,
//     this.dueDate,
//   });
// }

// // A course and its assessments
// class Course {
//   String code;
//   String name;
//   String semester; // e.g. F26, empty if not given
//   List<Assessment> assessments;

//   Course({
//     required this.code,
//     required this.name,
//     this.semester = '',
//     required this.assessments,
//   });

//   // Total weight of assessments that have a grade (e.g. 35 = 35% done)
//   double get weightCompleted {
//     double total = 0;
//     for (final a in assessments) {
//       if (a.grade != null) total += a.weight;
//     }
//     return total;
//   }

//   // Weighted average of graded assessments only
//   double? get currentGrade {
//     double earned = 0;
//     double gradedWeight = 0;

//     for (final a in assessments) {
//       if (a.grade != null) {
//         earned += a.grade! * a.weight;
//         gradedWeight += a.weight;
//       }
//     }

//     if (gradedWeight == 0) return null; // nothing graded yet
//     return earned / gradedWeight;
//   }
// }
