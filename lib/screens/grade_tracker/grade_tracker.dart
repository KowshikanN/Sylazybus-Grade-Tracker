import 'package:flutter/material.dart';

class GradeTrackerUI extends StatefulWidget {
  const GradeTrackerUI({super.key});

  @override
  State<GradeTrackerUI> createState() => _GradeTrackerUIState();
}

class _GradeTrackerUIState extends State<GradeTrackerUI> {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('My grade tracker screen'),
    );
  }
}