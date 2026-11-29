import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';

abstract class GeminiScannerService {
  Future<List<TaskModel>> scanRoutineFromImage(File imageFile);
  Future<List<TaskModel>> scanRoutineFromPdf(File pdfFile);
}

class ModularGeminiScannerService implements GeminiScannerService {
  @override
  Future<List<TaskModel>> scanRoutineFromImage(File imageFile) async {
    // Modular hook: Ready to pass image bytes to Gemini Vision API
    // Extracts timetable / syllabus entries directly into TaskModel list
    debugPrint('[GeminiScannerService] Scanning routine image: ${imageFile.path}');
    return [];
  }

  @override
  Future<List<TaskModel>> scanRoutineFromPdf(File pdfFile) async {
    // Modular hook: Ready to pass syllabus PDF to Gemini File API
    // Parses study modules, milestones, and deadlines into TaskModel list
    debugPrint('[GeminiScannerService] Scanning routine PDF: ${pdfFile.path}');
    return [];
  }
}
