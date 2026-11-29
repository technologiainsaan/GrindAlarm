import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../models/parsed_routine_task.dart';
import '../models/priority.dart';
import 'api_key_service.dart';

class GeminiRoutineException implements Exception {
  final String message;
  final bool isAuthError;

  GeminiRoutineException(this.message, {this.isAuthError = false});

  @override
  String toString() => message;
}

class GeminiRoutineService {
  static const String _model = 'gemini-2.5-flash';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';
  final _uuid = const Uuid();

  Future<List<ParsedRoutineTask>> scanRoutine({
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final apiKey = await ApiKeyService.getGeminiApiKey();
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw GeminiRoutineException(
        'Gemini API key is missing. Please configure it in Settings first.',
        isAuthError: true,
      );
    }

    final base64Data = base64Encode(bytes);

    final prompt = '''
You are GrindAlarm's AI routine & timetable extraction engine.
Analyze this document or image (which may contain handwritten timetables, study schedules, gym splits, or academic course routine/syllabi).
Extract each distinct actionable session, study block, class, assignment deadline, or workout.

Strictly output a JSON array of objects with the following schema:
[
  {
    "title": "Clear concise mission title",
    "category": "Workout" | "Syllabus" | "Grind Work" | "Assignment",
    "priority": "High" | "Medium" | "Low",
    "time": "HH:mm" (24-hour time format, e.g. 06:30, 14:00, 22:30)
  }
]

Rules:
1. Map category to the best match among: 'Workout', 'Syllabus', 'Grind Work', or 'Assignment'.
2. Map priority based on urgency or significance ('High', 'Medium', 'Low').
3. 'time' MUST be in 24-hour format "HH:mm". If a time range is given (e.g. 2 PM - 4 PM), use the end time as the deadline. If no specific time is stated, assign sensible intervals (e.g., morning 09:00, afternoon 14:00, night 22:00).
4. Output valid JSON only, without markdown formatting or surrounding explanations.
''';

    final requestBody = {
      'contents': [
        {
          'parts': [
            {
              'inline_data': {
                'mime_type': mimeType,
                'data': base64Data,
              }
            },
            {'text': prompt}
          ]
        }
      ],
      'generationConfig': {
        'response_mime_type': 'application/json',
        'temperature': 0.2,
      }
    };

    final uri = Uri.parse('$_baseUrl?key=$apiKey');

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        return _parseGeminiResponse(response.body);
      } else if (response.statusCode == 400 || response.statusCode == 403) {
        throw GeminiRoutineException(
          'Invalid Gemini API key or permission denied. Please verify your API key in Settings.',
          isAuthError: true,
        );
      } else if (response.statusCode == 429) {
        throw GeminiRoutineException(
          'Gemini API quota exceeded or rate limit hit. Please retry in a few moments.',
        );
      } else {
        throw GeminiRoutineException(
          'Gemini API request failed (HTTP ${response.statusCode}): ${response.reasonPhrase}',
        );
      }
    } on SocketException {
      throw GeminiRoutineException(
        'Network error. Please check your internet connection.',
      );
    } catch (e) {
      if (e is GeminiRoutineException) rethrow;
      throw GeminiRoutineException('Failed to scan routine: $e');
    }
  }

  List<ParsedRoutineTask> _parseGeminiResponse(String responseBody) {
    try {
      final jsonResponse = jsonDecode(responseBody) as Map<String, dynamic>;
      final candidates = jsonResponse['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw GeminiRoutineException('Gemini did not return any content.');
      }

      final content = candidates[0]['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List?;
      if (parts == null || parts.isEmpty) {
        throw GeminiRoutineException('Empty response parts from Gemini.');
      }

      String rawText = parts[0]['text'] as String? ?? '';

      // Strip possible markdown code blocks if present
      rawText = rawText.trim();
      if (rawText.startsWith('```json')) {
        rawText = rawText.substring(7);
      } else if (rawText.startsWith('```')) {
        rawText = rawText.substring(3);
      }
      if (rawText.endsWith('```')) {
        rawText = rawText.substring(0, rawText.length - 3);
      }
      rawText = rawText.trim();

      final decoded = jsonDecode(rawText);
      if (decoded is! List) {
        throw GeminiRoutineException('Expected a JSON array of tasks from Gemini.');
      }

      final now = DateTime.now();
      final List<ParsedRoutineTask> result = [];

      for (final item in decoded) {
        if (item is Map) {
          final title = item['title']?.toString().trim() ?? 'Routine Mission';
          final category = item['category']?.toString().trim() ?? 'Grind Work';
          final priorityStr = item['priority']?.toString().trim();
          final priority = Priority.fromString(priorityStr);
          final timeStr = item['time']?.toString().trim() ?? '22:00';

          final deadline = _calculateDeadline(timeStr, now);

          result.add(
            ParsedRoutineTask(
              id: _uuid.v4(),
              title: title,
              category: category,
              priority: priority,
              deadlineTime: deadline,
              isSelected: true,
            ),
          );
        }
      }

      if (result.isEmpty) {
        throw GeminiRoutineException(
          'Could not detect any actionable tasks in the uploaded document/image.',
        );
      }

      return result;
    } catch (e) {
      if (e is GeminiRoutineException) rethrow;
      throw GeminiRoutineException('Failed to parse Gemini response: $e');
    }
  }

  DateTime _calculateDeadline(String timeStr, DateTime now) {
    int hour = 22;
    int minute = 0;

    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        hour = int.tryParse(parts[0]) ?? 22;
        minute = int.tryParse(parts[1]) ?? 0;
      }
    } catch (_) {}

    DateTime candidate = DateTime(now.year, now.month, now.day, hour, minute);

    // If deadline time today has already passed, schedule for tomorrow
    if (candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }

    return candidate;
  }
}
