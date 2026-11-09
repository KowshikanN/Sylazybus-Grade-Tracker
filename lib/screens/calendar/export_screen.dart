import 'package:flutter/material.dart';

//the exportPopup that asks the user if they want to export the calendar to their Google Calendar after clicking the export button
void exportPopup(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Export'),
        content: Text(
          'Do you want to export the calendar to your Google Calendar?',
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  //TODO change this to use the logic to link the Google Calendar to the app
                  Navigator.pop(context);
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
