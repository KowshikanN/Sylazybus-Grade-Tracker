import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import '../../data_models/course.dart';
import '../../data_models/course_model.dart';
import 'scanner_screen.dart';

// Review screen where user will manually verify inputted data by parsers
class SyllabusReviewScreen extends StatefulWidget {
  final Course course;
  final CourseRepository repository;

  const SyllabusReviewScreen({
    super.key,
    required this.course,
    required this.repository,
  });

  @override
  State<SyllabusReviewScreen> createState() => _SyllabusReviewScreenState();
}

class _SyllabusReviewScreenState extends State<SyllabusReviewScreen> {
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _semesterController;

  // Working copy of assessments so edits don't mutate parent state directly
  late List<Assessment> _items;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.course.code);
    _nameController = TextEditingController(text: widget.course.name);
    _semesterController = TextEditingController(text: widget.course.semester);
    _items = List.from(widget.course.assessments);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  // Calculates the sum of all of the assessment weights to warn students if they don't hit 100%
  double get _totalWeight {
    double total = 0.0;
    for (final item in _items) {
      total += item.weight;
    }
    return total;
  }

  // Adds a blank item if an assessment was missed by the parser
  void _addNewAssessment() {
    setState(() {
      _items.add(
        // Leaves the inputs blank so the user can add them
        Assessment(name: '', weight: 0.0, dueDate: null, grade: null),
      );
    });
    // RIght after adding it opens the edit model
    _editAssessment(_items.length - 1);
  }

  // Removes the assesment if needed by user
  void _removeAssessment(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  // Opens an edit screen for an assessment
  void _editAssessment(int index) {
    final item = _items[index];
    final titleController = TextEditingController(text: item.name);
    final weightController = TextEditingController(
      text: item.weight > 0 ? item.weight.toString() : '',
    );
    DateTime? chosenDate = item.dueDate;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Edit Assessment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: item.name.isEmpty,
                  decoration: const InputDecoration(
                    labelText: 'Assessment Name',
                    hintText: 'e.g., Assignment 1 or Midterm',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Weight (%)',
                    hintText: 'e.g., 20',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      chosenDate != null
                          ? 'Due: ${DateFormat.yMMMd().format(chosenDate!)}'
                          : 'No due date set',
                      style: const TextStyle(fontSize: 13),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_month, size: 18),
                      label: Text(chosenDate != null ? 'Change' : 'Set Date'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: chosenDate ?? DateTime.now(),
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setModalState(() => chosenDate = picked);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final cleanName = titleController.text.trim();
                final parsedWeight =
                    double.tryParse(weightController.text) ?? 0.0;

                setState(() {
                  _items[index] = Assessment(
                    // Added so that so it stays populated if _items is being read before _handleSave()
                    code: item.code,
                    name: cleanName.isNotEmpty
                        ? cleanName
                        : 'Untitled Assessment',
                    weight: parsedWeight,
                    dueDate: chosenDate,
                    grade: item.grade,
                  );
                });

                Navigator.pop(dialogCtx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  /// Makes sure that the input is correct and adds the reviewed course
  Future<void> _handleSave() async {
    final code = _codeController.text.trim();
    final name = _nameController.text.trim();

    // Prevent saving completely blank course entries
    if (code.isEmpty && name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least a Course Code or Course Name.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final finalizedCourse = Course(
      code: code.isNotEmpty ? code : 'UNKNOWN',
      name: name.isNotEmpty ? name : 'Untitled Course',
      semester: _semesterController.text.trim(),
      assessments: _items,
    );

    await widget.repository.saveCourse(finalizedCourse);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Course "${finalizedCourse.code}" saved!'),
        backgroundColor: Colors.green,
      ),
    );

    // Returns true in order to notify ScannerScreen to refresh the list
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // added some tolerance for floating point weight sums
    final isWeightBalanced = (_totalWeight - 100.0).abs() < 0.1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Syllabus'),
        actions: [
          IconButton(
            tooltip: 'Confirm & Save',
            icon: const Icon(Icons.check),
            onPressed: _handleSave,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section for course identification
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Course Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _codeController,
                      decoration: const InputDecoration(
                        labelText: 'Course Code',
                        hintText: 'e.g. CIS*4030',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Course Name',
                        hintText: 'e.g. Mobile Computing',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _semesterController,
                      decoration: const InputDecoration(
                        labelText: 'Semester',
                        hintText: 'e.g. Fall 2026',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // A banner for the weight validation
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isWeightBalanced
                    ? Colors.green.withValues(alpha: 0.15)
                    : Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isWeightBalanced ? Colors.green : Colors.amber,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isWeightBalanced ? Icons.check_circle : Icons.warning_amber,
                    color: isWeightBalanced ? Colors.green : Colors.amber,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Total Weight: ${_totalWeight.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isWeightBalanced
                            ? Colors.green
                            : Colors.amber[800],
                      ),
                    ),
                  ),
                  if (!isWeightBalanced)
                    const Text(
                      'Target: 100%',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Header for the deliverables
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Assessments (${_items.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addNewAssessment,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Assessment'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // UI for the assessment cards
            if (_items.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    'No assessments detected. Tap "Add Assessment" to start.',
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _items.length,
                separatorBuilder: (_, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Card(
                    child: ListTile(
                      title: Text(
                        item.name.isNotEmpty ? item.name : 'Untitled Item',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        item.dueDate != null
                            ? 'Due: ${DateFormat.yMMMd().format(item.dueDate!)}'
                            : 'No due date',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${item.weight.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _editAssessment(index),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => _removeAssessment(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            // Save Confirmation Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _handleSave,
              child: const Text('Save & Confirm Course'),
            ),
          ],
        ),
      ),
    );
  }
}
