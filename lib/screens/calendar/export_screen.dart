import 'package:flutter/material.dart';
import 'package:device_calendar/device_calendar.dart';
import '../../data_models/course_model.dart';

//the exportPopup that asks the user if they want to export the calendar to their Google Calendar after clicking the export button
void exportPopup(
  BuildContext context,
  List<AssessmentAppointment> appointments,
) {
  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text('Export'),
        content: Text(
          appointments.isEmpty
              ? 'There are no assesments to export please import them!'
              : 'Do you want to export ${appointments.length} assesments to calendar your device Calendar?',
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: appointments.isEmpty
                    ? null
                    : () async {
                        Navigator.pop(dialogContext);
                        await _exportToDeviceCalendar(context, appointments);
                      },
                child: Text('Confirm'),
              ),
            ],
          ),
        ],
      );
    },
  );
}

// Will write all of the scheduled assessments to the user's device's calendar
Future<void> _exportToDeviceCalendar(
  BuildContext context,
  List<AssessmentAppointment> appointments,
) async {}

//TODO below
//Might need timezones from timezone package because device_calendar needs TZDateTime from timezone.
//complete the function to allow for export.
