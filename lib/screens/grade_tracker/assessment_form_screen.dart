import 'package:flutter/material.dart';

import '../../data_models/course_model.dart';

class AssessmentFormScreen extends StatefulWidget {
  final Assessment? existing; // null = adding, not null = editing
  final double
  otherWeight; // weight already used by the course's other assessments

  const AssessmentFormScreen({
    super.key,
    this.existing,
    required this.otherWeight,
  });

  @override
  State<AssessmentFormScreen> createState() => _AssessmentFormScreenState();
}

class _AssessmentFormScreenState extends State<AssessmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _weightController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _scoreController = TextEditingController();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    // Pre-fill the fields when editing
    final a = widget.existing;
    if (a != null) {
      _titleController.text = a.name;
      _weightController.text = _trim(a.weight);
      if (a.dueDate != null) _dueDateController.text = _toIsoDate(a.dueDate!);
      if (a.grade != null) _scoreController.text = _trim(a.grade!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _weightController.dispose();
    _dueDateController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  // 20.0 -> "20", 4.5 -> "4.5"
  String _trim(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toString();

  // DateTime -> "2026-10-19"
  String _toIsoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ---------- Validators ----------

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _validateWeight(String? value) {
    final weight = double.tryParse(value?.trim() ?? '');
    if (weight == null) return 'Enter a number';
    if (weight <= 0 || weight > 100) return 'Must be between 0 and 100';
    final total = weight + widget.otherWeight;
    if (total > 100) {
      return 'Total course weight would be ${_trim(total)}% (max 100%)';
    }
    return null;
  }

  String? _validateDueDate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null; // optional
    final validFormat = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text);
    if (!validFormat || DateTime.tryParse(text) == null) {
      return 'Use YYYY-MM-DD';
    }
    return null;
  }

  String? _validateScore(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null; // optional, not graded yet
    final score = double.tryParse(text);
    if (score == null) return 'Enter a number';
    if (score < 0 || score > 100) return 'Must be between 0 and 100';
    return null;
  }

  // ---------- Confirm ----------

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;

    final dueText = _dueDateController.text.trim();
    final scoreText = _scoreController.text.trim();

    final assessment = Assessment(
      name: _titleController.text.trim(),
      weight: double.parse(_weightController.text.trim()),
      dueDate: dueText.isEmpty ? null : DateTime.parse(dueText),
      grade: scoreText.isEmpty ? null : double.parse(scoreText),
    );

    // "Assessment Created!" or "Edit Saved!" message
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isEditing ? 'Edit Assessment' : 'Add an Assessment'),
        content: Text(_isEditing ? 'Edit Saved!' : 'Assessment Created!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    Navigator.pop(context, assessment);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Assessment' : 'Add an Assessment'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Project M01',
              ),
              validator: _validateTitle,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Weight (%)',
                hintText: '4.0',
              ),
              validator: _validateWeight,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dueDateController,
              keyboardType: TextInputType.datetime,
              decoration: const InputDecoration(
                labelText: 'Due Date (YYYY-MM-DD, optional)',
                hintText: '2026-10-19',
              ),
              validator: _validateDueDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _scoreController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Score ?/100 (optional)',
                hintText: 'Leave empty if not graded yet',
              ),
              validator: _validateScore,
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: _confirm, child: const Text('Confirm')),
          ],
        ),
      ),
    );
  }
}
