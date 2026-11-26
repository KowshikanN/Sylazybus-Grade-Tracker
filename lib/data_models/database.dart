// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';

// import 'course.dart';

// //import 'package:sqflite/sqflite.dart';

// class DatabaseService {
//   static Database? _db;
//   static final DatabaseService instance = DatabaseService._constructor();

//   //course column names
//   final String _courseTableName = "course";
//   final String _courseIdColumnName = "id";
//   final String _courseNameColumnName = "name";
//   final String _courseCodeColumnName = "code";
//   final String _courseSemesterColumnName = "semester";

//   //assessment column names
//   final String _assessmentTableName = "assessment";
//   final String _assessmentIdColumnName = "id";
//   final String _assessmentAssessmentColumnName = "name";
//   final String _assessmentCourseCodeColumnName = "courseId";
//   final String _assessmentWeightColumnName = "weight";
//   final String _assessmentDueDateColumnName = "dueDate";
//   final String _assessmentGradeColumnName = "grade";

//   DatabaseService._constructor();

//   Future<Database> get database async {
//     if (_db != null) return _db!;
//     _db = await getDatabase();
//     return _db!;
//   }

//   Future<Database> getDatabase() async {
//     final databaseDirPath = await getDatabasesPath();
//     final databasePath = join(databaseDirPath, "master_db.db");
//     final database = await openDatabase(
//       databasePath,
//       version: 1,
//       onCreate: (db, version) async {
//         await db.execute('''
//         CREATE TABLE $_courseTableName (
//           $_courseIdColumnName INTEGER PRIMARY KEY,
//           $_courseNameColumnName TEXT NOT NULL,
//           $_courseCodeColumnName TEXT NOT NULL UNIQUE,
//           $_courseSemesterColumnName TEXT
//         )
//      ''');
//         await db.execute('''
//         CREATE TABLE $_assessmentTableName (
//           $_assessmentIdColumnName INTEGER PRIMARY KEY,
//           $_assessmentAssessmentColumnName TEXT NOT NULL,
//           $_assessmentCourseCodeColumnName TEXT NOT NULL,
//           $_assessmentDueDateColumnName TEXT,
//           $_assessmentWeightColumnName REAL,
//           $_assessmentGradeColumnName REAL,

//           FOREIGN KEY ($_assessmentCourseCodeColumnName)
//           REFERENCES $_courseTableName ($_courseCodeColumnName)
//           ON DELETE CASCADE
//           ON UPDATE CASCADE
        
//         )

//     ''');
//       },
//     );
//     return database;
//   }

//   //adds a course to the table
//   Future<int> addCourse(
//     String courseName,
//     String courseCode,
//     String semester,
//   ) async {
//     final db = await database;
//     return await db.insert(_courseTableName, {
//       _courseNameColumnName: courseName,
//       _courseCodeColumnName: courseCode,
//       _courseSemesterColumnName: semester,
//     });
//   }

//   //gets the list of courses
//   Future<List<Course>?> getCourses() async {
//     final db = await database;
//     final data = await db.query(_courseTableName);
//     List<Course> courses = data
//         .map(
//           (e) => Course(
//             name: e[_courseNameColumnName] as String,
//             code: e[_courseCodeColumnName] as String,
//             semester: e[_courseSemesterColumnName] as String? ?? '',
//             assessments: [],
//           ),
//         )
//         .toList();
//     return courses;
//   }

//   //gets the id of a course in the database based on course code
//   Future<int?> getCourseFromAssessment(String code) async {
//     final db = await database;
//     final course = await db.query(
//       _courseTableName,
//       where: '$_courseCodeColumnName = ?',
//       whereArgs: [code],
//     );

//     if (course.isEmpty) {
//       return null;
//     }
//     final e = course.first;

//     return e[_courseIdColumnName] as int;
//   }

//   //update course information. Reason for the oldCourse code is so that if the course code is changed, still able to reference the correct row during the update process
//   Future<int> updateCourse(
//     String courseName,
//     String courseCode,
//     String semester,
//     String oldCourseCode,
//   ) async {
//     final db = await database;
//     return await db.update(
//       _courseTableName,
//       {
//         _courseNameColumnName: courseName,
//         _courseCodeColumnName: courseCode,
//         _courseSemesterColumnName: semester,
//       },
//       where: '$_courseCodeColumnName = ?',
//       whereArgs: [oldCourseCode],
//     );
//   }

//   //deletes a course using the coursecode
//   Future<int> deleteCourse(String courseCode) async {
//     final db = await database;
//     return await db.delete(
//       _courseTableName,
//       where: '$_courseCodeColumnName = ?',
//       whereArgs: [courseCode],
//     );
//   }

//   //add an assessment
//   Future<int> addAssessment(
//     String assessmentName,
//     String courseCode,
//     DateTime? dueDate,
//     double? grade,
//     double? weight,
//   ) async {
//     final db = await database;
//     return await db.insert(_assessmentTableName, {
//       _assessmentAssessmentColumnName: assessmentName,
//       _assessmentCourseCodeColumnName: courseCode,
//       _assessmentDueDateColumnName: dueDate?.toIso8601String(),
//       _assessmentGradeColumnName: grade,
//       _assessmentWeightColumnName: weight,
//     });
//   }

//   //gets the list of assessments
//   Future<List<Assessment>?> getAllAssessments() async {
//     final db = await database;
//     final data = await db.query(_assessmentTableName);
//     List<Assessment> assessments = data
//         .map(
//           (e) => Assessment(
//             id: e[_assessmentIdColumnName] as int,
//             name: e[_assessmentAssessmentColumnName] as String,
//             code: e[_assessmentCourseCodeColumnName] as String,
//             weight: (e[_assessmentWeightColumnName] as num).toDouble(),
//             grade: (e[_assessmentGradeColumnName] as num?)?.toDouble(),
//             dueDate: e[_assessmentDueDateColumnName] == null
//                 ? null
//                 : DateTime.parse(e[_assessmentDueDateColumnName] as String),
//           ),
//         )
//         .toList();
//     return assessments;
//   }

//   //gets the list of assessments based on courseCode
//   Future<List<Assessment>?> getCourseAssessments(String courseCode) async {
//     final db = await database;
//     final data = await db.query(
//       _assessmentTableName,
//       where: '$_assessmentCourseCodeColumnName = ?',
//       whereArgs: [courseCode],
//     );
//     List<Assessment> assessments = data
//         .map(
//           (e) => Assessment(
//             id: e[_assessmentIdColumnName] as int,
//             name: e[_assessmentAssessmentColumnName] as String,
//             code: e[_assessmentCourseCodeColumnName] as String,
//             weight: (e[_assessmentWeightColumnName] as num).toDouble(),
//             grade: (e[_assessmentGradeColumnName] as num?)?.toDouble(),
//             dueDate: e[_assessmentDueDateColumnName] == null
//                 ? null
//                 : DateTime.parse(e[_assessmentDueDateColumnName] as String),
//           ),
//         )
//         .toList();
//     return assessments;
//   }

//   //gets an individual assessment based on id
//   Future<Assessment?> getAssessment(int id) async {
//     final db = await database;
//     final data = await db.query(
//       _assessmentTableName,
//       where: '$_assessmentIdColumnName = ?',
//       whereArgs: [id],
//     );

//     if (data.isEmpty) {
//       return null;
//     }

//     final e = data.first;

//     return Assessment(
//       id: e[_assessmentIdColumnName] as int,
//       name: e[_assessmentAssessmentColumnName] as String,
//       code: e[_assessmentCourseCodeColumnName] as String,
//       weight: (e[_assessmentWeightColumnName] as num).toDouble(),
//       grade: (e[_assessmentGradeColumnName] as num?)?.toDouble(),
//       dueDate: e[_assessmentDueDateColumnName] == null
//           ? null
//           : DateTime.parse(e[_assessmentDueDateColumnName] as String),
//     );
//   }

//   //updates the assessment based on assessment id
//   Future<int> updateAssessment(Assessment assessment) async {
//     final db = await database;
//     return await db.update(
//       _assessmentTableName,
//       {
//         _assessmentAssessmentColumnName: assessment.name,
//         _assessmentDueDateColumnName: assessment.dueDate?.toIso8601String(),
//         _assessmentGradeColumnName: assessment.grade,
//         _assessmentWeightColumnName: assessment.grade,
//       },
//       where: '$_assessmentIdColumnName = ?',
//       whereArgs: [assessment.id],
//     );
//   }

//   //delete an assessment based on id
//   Future<int> deleteAssessment(Assessment assessment) async {
//     final db = await database;
//     return await db.delete(
//       _assessmentTableName,
//       where: '$_assessmentIdColumnName = ?',
//       whereArgs: [assessment.id],
//     );
//   }
// }
