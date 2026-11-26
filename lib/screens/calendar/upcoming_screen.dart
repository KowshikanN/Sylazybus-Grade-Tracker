import 'package:flutter/material.dart';

// import '../../data_models/appointment_structure.dart';
import '../../data_models/course_model.dart';
import '../../theme/application_theme.dart';

//loads the notification/upocoming page when the bell icon is clicked only shows events that are due within 24 hours
void upcomingScreen(
  BuildContext context,
  List<AssessmentAppointment> assessment,
) {
  showDialog(
    context: context,
    builder: (context) {
      //used to sort the assessments by endtime for when we display them in the list
      assessment.sort((a, b) => a.endTime.compareTo(b.endTime));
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
                padding: const EdgeInsets.symmetric(horizontal: 15),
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
                      return Card(
                        color: SylazyTheme.cardGrey,
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                assessment[index].assignmentName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Weight: ${assessment[index].weight}',
                                style: const TextStyle(
                                  color: SylazyTheme.greyText,
                                ),
                              ),
                              Text(
                                'Due in: ${assessment[index].endTime.difference(DateTime.now()).inHours} hours',
                                style: const TextStyle(
                                  color: SylazyTheme.greyText,
                                ),
                              ),

                              // Only show semester if one was entered
                            ],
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
