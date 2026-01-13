// FILE: lib/services/curriculum_service.dart

import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/curriculum_models.dart';

class CurriculumService {
  static Map<String, Grade>? _curriculum;

  // Load curriculum from JSON file
  static Future<void> loadCurriculum() async {
    if (_curriculum != null) return; // Already loaded

    try {
      final String jsonString = await rootBundle.loadString('assets/config/curriculum_config.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      final curriculumData = jsonData['curriculum'] as Map<String, dynamic>;
      _curriculum = {};

      curriculumData.forEach((key, value) {
        _curriculum![key] = Grade.fromJson(value as Map<String, dynamic>);
      });
    } catch (e) {
      print('Error loading curriculum: $e');
      _curriculum = {};
    }
  }

  // Get grade data by grade number
  static Future<Grade?> getGradeData(int gradeNumber) async {
    await loadCurriculum();
    return _curriculum?['grade_$gradeNumber'];
  }

  // Get all subjects for a grade
  static Future<List<Subject>> getSubjectsForGrade(int gradeNumber) async {
    final grade = await getGradeData(gradeNumber);
    return grade?.subjects ?? [];
  }

  // Get specific subject by ID for a grade
  static Future<Subject?> getSubject(int gradeNumber, String subjectId) async {
    final subjects = await getSubjectsForGrade(gradeNumber);
    try {
      return subjects.firstWhere((s) => s.id == subjectId);
    } catch (e) {
      return null;
    }
  }

  // Get chapters for a subject
  static Future<List<Chapter>> getChapters(int gradeNumber, String subjectName) async {
    final subjects = await getSubjectsForGrade(gradeNumber);
    
    try {
      final subject = subjects.firstWhere(
        (s) => s.name.toLowerCase() == subjectName.toLowerCase(),
      );
      return subject.chapters;
    } catch (e) {
      return [];
    }
  }

  // Get specific chapter
  static Future<Chapter?> getChapter(int gradeNumber, String subjectName, int chapterNumber) async {
    final chapters = await getChapters(gradeNumber, subjectName);
    try {
      return chapters.firstWhere((c) => c.number == chapterNumber);
    } catch (e) {
      return null;
    }
  }

  // Get grade info (name, description, emoji)
  static Future<Map<String, String>> getGradeInfo(int gradeNumber) async {
    final grade = await getGradeData(gradeNumber);
    if (grade == null) {
      return {
        'name': 'Grade $gradeNumber',
        'description': 'CBSE (NCERT Syllabus)',
        'emoji': '🌱',
      };
    }
    return {
      'name': grade.name,
      'description': grade.description,
      'emoji': grade.emoji,
    };
  }
}
