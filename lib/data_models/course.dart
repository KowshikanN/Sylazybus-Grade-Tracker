// One assessment in a course (assignment, quiz, midterm...)
class Assessment {
  String name;
  double weight; // % of final grade, e.g. 20 = 20%
  double? grade; // % scored, null = not graded yet

  Assessment({required this.name, required this.weight, this.grade});
}

// A course and its assessments
class Course {
  String code;
  String name;
  List<Assessment> assessments;

  Course({required this.code, required this.name, required this.assessments});

  // Weighted average of graded assessments only
  double? get currentGrade {
    double earned = 0;
    double gradedWeight = 0;

    for (final a in assessments) {
      if (a.grade != null) {
        earned += a.grade! * a.weight;
        gradedWeight += a.weight;
      }
    }

    if (gradedWeight == 0) return null; // nothing graded yet
    return earned / gradedWeight;
  }
}
