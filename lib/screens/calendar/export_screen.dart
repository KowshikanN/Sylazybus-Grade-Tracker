import 'package:flutter/material.dart';
import 'package:device_calendar/device_calendar.dart';
import '../../data_models/course_model.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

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
              ? 'There are no assessments to export please import them!'
              : 'Do you want to export ${appointments.length} assessments to calendar your device Calendar?',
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
) async {
  final messenger = ScaffoldMessenger.of(context);
  final calendarPlugin = DeviceCalendarPlugin();

  // Requests for the calendar permission if it is not already given by user
  var statusOfPermissions = await calendarPlugin.hasPermissions();
  if (statusOfPermissions.isSuccess && !(statusOfPermissions.data ?? false)) {
    statusOfPermissions = await calendarPlugin.requestPermissions();
  }
  if (!statusOfPermissions.isSuccess || !(statusOfPermissions.data ?? false)) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Calendar permission were denied.')),
    );
    return;
  }

  // Finds the default calendar that can be edited or it will fall back to first editable calendar
  final calendarsResult = await calendarPlugin.retrieveCalendars();
  final calendarsEditable = (calendarsResult.data ?? [])
      .where((cal) => cal.isReadOnly == false && cal.id != null)
      .toList();

  if (calendarsEditable.isEmpty) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('No editable calendar found on this device.'),
      ),
    );
    return;
  }

  Calendar targetCalendar = calendarsEditable.first;
  for (final cal in calendarsEditable) {
    if (cal.isDefault == true) {
      targetCalendar = cal;
      break;
    }
  }

  // Initializes the timezone database before creating the TZDateTime objects
  tz.initializeTimeZones();

  // Adds each of the assessment to the target calendar
  int exportedCount = 0;
  for (final assessment in appointments) {
    final event = Event(
      targetCalendar.id,
      title: '${assessment.course}: ${assessment.assignmentName}',
      description:
          'Weight: ${assessment.weight} | Status: ${assessment.status}',
      start: tz.TZDateTime.from(assessment.startTime, tz.local),
      end: tz.TZDateTime.from(assessment.endTime, tz.local),
    );

    final result = await calendarPlugin.createOrUpdateEvent(event);
    if (result?.isSuccess == true) {
      exportedCount++;
    }
  }

  messenger.showSnackBar(
    SnackBar(
      content: Text(
        'Exported $exportedCount assessment(s) to ${targetCalendar.name ?? "Calendar"}.',
      ),
    ),
  );
}
