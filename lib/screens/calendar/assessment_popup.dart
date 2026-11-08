import 'package:flutter/material.dart';

import 'appointment_structure.dart';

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
