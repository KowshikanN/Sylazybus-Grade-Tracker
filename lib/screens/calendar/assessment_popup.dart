import 'package:flutter/material.dart';
// import '../../data_models/appointment_structure.dart';
import '../../data_models/course_model.dart';

//loads the popup so we can call it in the sfCalander widget
void assessmentPopup(BuildContext context, AssessmentAppointment assessment) {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        alignment: Alignment.topRight,
        insetPadding: EdgeInsets.only(
          top: MediaQuery.of(context).size.height * 0.05,
          left: MediaQuery.of(context).size.width * 0.20,
          right: MediaQuery.of(context).size.width * 0,
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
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
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                assessment.assignmentName,
                style: TextStyle(fontSize: 24),
                textAlign: TextAlign.center,
              ),
            ),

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
