import 'package:flutter/material.dart';

import '../../data_models/course.dart';

class FinalExamCalculatorScreen extends StatefulWidget {
  final Course course;

  const FinalExamCalculatorScreen({super.key, required this.course});

  @override
  State<FinalExamCalculatorScreen> createState() =>
      _FinalExamCalculatorScreenState();
}

class _FinalExamCalculatorScreenState extends State<FinalExamCalculatorScreen> {
  // Pre-filled from the course: current average + weight of an ungraded "final"
  late final _current = TextEditingController(
    text: widget.course.currentGrade?.toStringAsFixed(1) ?? '',
  );
  late final _weight = TextEditingController(
    text:
        widget.course.assessments
            .where(
              (a) => a.grade == null && a.name.toLowerCase().contains('final'),
            )
            .map((a) => a.weight.toString())
            .firstOrNull ??
        '',
  );
  final _target = TextEditingController();

  @override
  void dispose() {
    for (final c in [_current, _weight, _target]) {
      c.dispose();
    }
    super.dispose();
  }

  String _result() {
    final current = double.tryParse(_current.text);
    final weight = double.tryParse(_weight.text);
    final target = double.tryParse(_target.text);

    if (current == null || target == null || weight == null) {
      return 'Fill in all three fields';
    }
    if (weight <= 0 || weight > 100) return 'Weight must be between 0 and 100';

    final w = weight / 100;
    final needed = (target - current * (1 - w)) / w;

    if (needed <= 0) return 'Required: 0%\nAchievable: YES (already secured)';
    final score = needed.toStringAsFixed(1);
    if (needed > 100) {
      final best = current * (1 - w) + 100 * w; // if you get 100% on the final
      return 'Required: $score%\nAchievable: NO\n'
          'Best you can get: ${best.toStringAsFixed(1)}%';
    }
    return 'Required: $score%\nAchievable: YES';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.course.code} Final Calculator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (controller, label) in [
            (_current, 'Current Standing (%)'),
            (_weight, 'Final Exam Weight (%)'),
            (_target, 'Desired Final Grade (%)'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: label),
                onChanged: (_) => setState(() {}), // live update
              ),
            ),
          const SizedBox(height: 12),
          Text(
            _result(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
