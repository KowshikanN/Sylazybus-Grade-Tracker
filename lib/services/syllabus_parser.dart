import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import '../data_models/course.dart';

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

    // MIGHT CHANGE!!: Only check the first 4 pages to reduce processing time
    final pagesToScan = document.pagesCount > 4 ? 4 : document.pagesCount;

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
    final model = GenerativeModel(
      model: 'gemini-3.5-flash',
      apiKey: _geminiApiKey,
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );

    // Finds the grading section so we don't send big chunks of text to the AI
    String neededSection = fullOcrText;
    final assessmentStart = fullOcrText.indexOf(
      RegExp(
        r'(?:4\s+ASSESSMENT|Assessment\s+Breakdown|Grading\s+Scheme|Evaluation\s+Scheme|Dates\s+and\s+Distribution)',
        caseSensitive: false,
      ),
    );
    if (assessmentStart != -1) {
      neededSection = fullOcrText.substring(
        assessmentStart > 200 ? assessmentStart - 200 : 0,
      );
    }

    final draftJson = jsonEncode({
      'code': initalParsedDraft.code,
      'name': initalParsedDraft.name,
      'semester': initalParsedDraft.semester,
      'initialAssessments': initalParsedDraft.assessments
          .map(
            (a) => {
              'name': a.name,
              'weight': a.weight,
              'dueDate': a.dueDate?.toIso8601String(),
            },
          )
          .toList(),
    });

    final prompt =
        '''
You will be an academic course syllabus data extractor.
You will need to analyze the following course outline text and extract all the information from the grading distribution table.

EXTREMEY IMPORTANT INSTRUCTION:
Do NOT completly trust the first Regex Draft if they conflict with the text.
Tables will often have column order like "Deliverable | Date | Weight". I need you to reconstruct each row by matching each assessment title directly with the specific percentage (%) that belongs to THAT EXACT item in the table row. Please do NOT shift percentages across rows.

First Regex Draft:
$draftJson

Focused Syllabus Text:
"""
$neededSection
"""

Requirements:
1. "code": Course code for exmaple, "CIS*4030", "CIS*3150".
2. "name": The official course title for example, "Mobile Computing", "Theory of Computation".
3. "semester": The academic term for example, "Fall 2026".
4. "assessments": The list of primary graded deliverables which include.
   - "name": Clean assignment/exam title without percentage numbers or column labels.
   - "weight": The exact number percentage that belongs to this exact item. The primary assessment weight components MUST sum to 100.0%.
   - "dueDate": I need the ISO-8601 string if explicitly stated, or null if no due date is listed but try to look for the due dates when you can.
   - Exclude the grading policy rules, passing thresholds for example, "must get at least 50%", or any late penalty descriptions.

I need you to respond ONLY with valid JSON:
{
  "code": "string",
  "name": "string",
  "semester": "string",
  "assessments": [
    {
      "name": "string",
      "weight": 0.0,
      "dueDate": null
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
