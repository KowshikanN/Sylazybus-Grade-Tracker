import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
// import '../data_models/course.dart';
import '../../data_models/course_model.dart';

class SyllabusParser {
  // Gets the api key that was given using --dart-define-from-file=.env
  static const String _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  // Runs the OCR on chosen image file either through camera or image picker
  Future<Course> parseImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final RecognizedText recognized = await _recognizer.processImage(
      inputImage,
    );
    return _executeTwoStagePipeline(recognized.text);
  }

  // Ateempts to render the syllabus PDF pages to a temp image so the ML Kit can extract the text effectivly
  Future<Course> parsePdf(File pdfFile) async {
    final document = await PdfDocument.openFile(pdfFile.path);
    final StringBuffer fullText = StringBuffer();
    final tempDir = await getTemporaryDirectory();

    // MIGHT CHANGE!!: Only check the first 10 pages to reduce processing time
    final pagesToScan = document.pagesCount > 10 ? 10 : document.pagesCount;

    for (int i = 1; i <= pagesToScan; i++) {
      final page = await document.getPage(i);
      final pageImage = await page.render(
        width: page.width,
        height: page.height,
        format: PdfPageImageFormat.jpeg,
      );
      await page.close();

      if (pageImage != null) {
        // Writes the page render to a temp directory to allow for the ML Kit to process
        final tempFile = File('${tempDir.path}/page_$i.jpg');
        await tempFile.writeAsBytes(pageImage.bytes);

        final inputImage = InputImage.fromFile(tempFile);
        final recognized = await _recognizer.processImage(inputImage);
        fullText.writeln(recognized.text);
        // Cleans up temp render when done
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      }
    }

    await document.close();
    return _executeTwoStagePipeline(fullText.toString());
  }

  Future<Course> _executeTwoStagePipeline(String extractedTextInfo) async {
    // Runs with local custom regex first to grab any titles, course codes, and weights.
    final initalParsedDraft = _extractWithRegex(extractedTextInfo);

    // If an api key is given to the program it sends the raw data and images/pdf to AI to parse
    if (_geminiApiKey.isNotEmpty) {
      try {
        debugPrint('Sending all information to AI...');
        final cleanedAiCourseInfo = await _verifyWithGemini(
          extractedTextInfo,
          initalParsedDraft,
        );
        if (cleanedAiCourseInfo != null &&
            cleanedAiCourseInfo.assessments.isNotEmpty) {
          return cleanedAiCourseInfo;
        }
      } catch (e) {
        // WIll keep the regex output that was extracted if the API call fails or there's no internet
        debugPrint(
          'AI connection failed, continuing with the Regex parser only: $e',
        );
      }
    }

    return initalParsedDraft;
  }

  // connects to AI and sets up ai model
  Future<Course?> _verifyWithGemini(
    String fullOcrText,
    Course initalParsedDraft,
  ) async {
    // Changed to 3.5 flash lite so we can use more tokens and more uptime
    final model = GenerativeModel(
      model: 'gemini-3.5-flash-lite',
      apiKey: _geminiApiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        // Temp at 0 so the AI doesnt create its own information and sticks to the documents
        temperature: 0.0,
      ),
    );

    final prompt =
        '''
Hey, this is a student calendar and grade tracking app. I need you to go through this university course outline and pull out every individual deliverable so students can track them.

Here is the full text extracted from the syllabus:
"""
$fullOcrText
"""

Please follow these guidelines when extracting the data:
1. Course Info:
   - Grab the course code for example "CIS*4030", "MATH*1200", course title, and semester term/year.

2. Please Make Sure to Break Down Every Recurring or Multi Part Deliverable (Do NOT leave them grouped):
   - Every item in the "assessments" must be a single, actionable submission, test, or task—never a lumped summary category.
   - I need you to check both the grading table AND the surrounding descriptions/schedules for any clues that a category actually consists of multiple tasks:
     * Explicit sub-items for example like '+' breakdowns, Phase 1/2, or Milestones.
     * Counts written in parentheses OR in sentences for example like "Assignments (4)", "complete nine of these", "weekly quizzes", or "submitted in 3 batches".
   - If individual weights are listed for each of the part, use those exact numbers.
   - If only one total percentage is given for multiple tasks, please divide that percentage evenly across the individual tasks for example, 20% split across 4 tasks = 5.0% each, or 10% split across 9 tasks = 1.11% each.
   - Never output both the parent total AND the split sub-items meaning please make you there is no double-counting.

3. You Need to Make Sure to Find the Due Dates Across the Whole Document:
   - If the grading table just gives a week range for example like "Weeks 2-4" or leaves the date blank, scan the entire course schedule, calendar, and policy paragraphs to find the actual dates for each individual task or batch.
   - Format all found dates as "YYYY-MM-DD" using the course year. If a deliverable truly has no specific date and you cannot find it anywhere in the outline for example like a presentation whose date depends on group sign-ups, leave "dueDate" as null.

4. Check the Weights:
   - Read the numbers directly from the syllabus text do not shift percentages between rows or guess any of the numbers.
   - The sum of all items in "assessments" MUST add up to 100.0% within rounding.

5. Ignore Any Policy Text:
   - Do not include anything like minimum passing thresholds for example like "must score at least 50%", grading formulas, bonus marks, or late penalty rules.

Please output ONLY a valid JSON object matching this exact schema, fill out the "mathCheck" first to verify your splits and dates before listing the assessments:
{
  "mathCheck": "Briefly list each grading category, how many individual deliverables it splits into, the weight per item, and where you found their dates.",
  "code": "string",
  "name": "string",
  "semester": "string",
  "assessments": [
    {
      "name": "string",
      "weight": 0.0,
      "dueDate": "YYYY-MM-DD" or null
    }
  ]
}
''';

    final response = await model.generateContent([Content.text(prompt)]);
    final rawJson = response.text;
    if (rawJson == null || rawJson.isEmpty) return null;

    final Map<String, dynamic> data = jsonDecode(rawJson);
    final List<dynamic> rawAssessments = data['assessments'] ?? [];

    // Map the JSON into the Assessment models
    final verifiedAssessments = rawAssessments.map((item) {
      DateTime? date;
      try {
        if (item['dueDate'] != null) {
          date = DateTime.parse(item['dueDate'].toString());
        }
      } catch (_) {
        // ALlows for the user to input correct value if it cannot be parsed
        date = null;
      }

      return Assessment(
        name: item['name'].toString(),
        weight: (item['weight'] as num?)?.toDouble() ?? 0.0,
        dueDate: date,
        grade: null,
      );
    }).toList();

    return Course(
      code: data['code']?.toString() ?? initalParsedDraft.code,
      name: data['name']?.toString() ?? initalParsedDraft.name,
      semester: data['semester']?.toString() ?? initalParsedDraft.semester,
      assessments: verifiedAssessments,
    );
  }

  // AN offline Regex heuristics set for extracting any basic course details and weights
  Course _extractWithRegex(String text) {
    // Attempts to match course codes like CIS*4030
    String code = '';
    final codeMatch = RegExp(
      r'\b([A-Z]{2,5})\s*[*_\-/\s]?\s*([0-9]{3,4}[A-Z]?)\b',
      caseSensitive: false,
    ).firstMatch(text);

    if (codeMatch != null) {
      code =
          '${codeMatch.group(1)!.toUpperCase()}*${codeMatch.group(2)!.toUpperCase()}';
    }

    // Tries to match the course name by checking next to the course code because it is usally near it
    String name = '';
    final cleanCodeForRegex = code.replaceAll('*', r'[*_\-\s]?');
    final nameMatch = RegExp(
      '$cleanCodeForRegex\\s*[:\\-–—|]?\\s*([A-Za-z0-9&, ]{3,45})',
      caseSensitive: false,
    ).firstMatch(text);

    if (nameMatch != null) {
      final raw = nameMatch.group(1)!.split('\n').first.trim();
      final cleaned = raw
          .replaceAll(
            RegExp(r'Course Outline|DRAFT.*|Section.*', caseSensitive: false),
            '',
          )
          .trim();
      if (cleaned.length > 2) name = cleaned;
    }

    // Tires to match for semester in the form of example Fall 2026
    String semester = '';
    final semMatch = RegExp(
      r'\b(Fall|Winter|Spring|Summer)\s+(20\d{2})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (semMatch != null) {
      semester = '${semMatch.group(1)} ${semMatch.group(2)}';
    }

    // Uses a list to go line by line to check for assessment name and percentage
    final List<Assessment> assessments = [];
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final percentRegex = RegExp(r'(\d{1,2}(?:\.\d+)?)\s*%');

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final match = percentRegex.firstMatch(line);
      if (match == null) continue;

      // If the weight is a werid number like 0% or above 70% then we skip them
      final weight = double.tryParse(match.group(1)!) ?? 0.0;
      if (weight <= 0 || weight > 70) continue;

      String title = line.substring(0, match.start).trim();
      // If it cannot find the assesment next to the percentage it checks above it
      if (title.isEmpty && i > 0) {
        title = lines[i - 1].trim();
      }

      // Filters out the policy sentences that talk about grades rather than the assignments themseveles
      final lower = (title + line).toLowerCase();
      if (lower.contains('grade of') ||
          lower.contains('at least') ||
          lower.contains('minimum') ||
          lower.contains('penalty') ||
          lower.contains('passing grade') ||
          lower.contains('course work sxn')) {
        continue;
      }

      // Cleans the assesment names by getting rid of punctuation, numbers, and table headers
      final cleanTitle = title
          .replaceAll(RegExp(r'[:\-–—|_|()\[\]]'), ' ')
          .replaceAll(
            RegExp(
              r'\b(?:Date|Weight|Weighting|Due|Description)\b',
              caseSensitive: false,
            ),
            '',
          )
          .replaceAll(RegExp(r'^\d+\s*[\.\)]?\s*'), '')
          .trim();

      //Tires to get rid of duplicates names and values and gets rid of any titles that are less than 3 letters
      if (cleanTitle.length >= 3 &&
          !assessments.any(
            (a) => a.name.toLowerCase() == cleanTitle.toLowerCase(),
          )) {
        assessments.add(
          Assessment(
            name: cleanTitle.length > 35
                ? cleanTitle.substring(0, 35)
                : cleanTitle,
            weight: weight,
            dueDate: _parseRegexDate(line),
            // If no date on this line we defult to null so user can input
            grade: null,
          ),
        );
      }
    }

    return Course(
      code: code,
      name: name,
      semester: semester,
      assessments: assessments,
    );
  }

  // A quick date regex to attempt to try to detect months and days in the form Oct 12
  DateTime? _parseRegexDate(String text) {
    final monthRegex = RegExp(
      r'\b(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?\s+(\d{1,2})(?:st|nd|rd|th)?\b',
      caseSensitive: false,
    );
    final match = monthRegex.firstMatch(text);

    if (match != null) {
      const monthMap = {
        'jan': 1,
        'feb': 2,
        'mar': 3,
        'apr': 4,
        'may': 5,
        'jun': 6,
        'jul': 7,
        'aug': 8,
        'sep': 9,
        'oct': 10,
        'nov': 11,
        'dec': 12,
      };
      final mStr = match.group(1)!.toLowerCase().substring(0, 3);
      final month = monthMap[mStr] ?? 10;
      final day = int.tryParse(match.group(2)!) ?? 15;
      return DateTime(DateTime.now().year, month, day);
    }
    return null;
  }

  // Gets rid of the OCR's resources when it isnt needed anymore
  void dispose() => _recognizer.close();
}
