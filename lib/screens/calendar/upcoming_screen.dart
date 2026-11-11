import 'package:flutter/material.dart';

import '../../data_models/appointment_structure.dart';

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
                                .inHours >=
                            0 &&
                        assessment[index].endTime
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
                    } else {
                      return SizedBox(width: double.infinity);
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
