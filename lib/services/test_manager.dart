// FILE: lib/services/test_manager.dart
// UPDATED: Added questionScores and questionEvaluations for LLM evaluation data

import 'package:flutter/material.dart';

class TestManager {
  // Singleton pattern
  static final TestManager _instance = TestManager._internal();
  factory TestManager() => _instance;
  TestManager._internal();

  // Store all tests
  final List<CustomTest> _tests = [];

  // Get all tests
  List<CustomTest> get tests => List.unmodifiable(_tests);
  
  // Get upcoming tests (not completed)
  List<CustomTest> get upcomingTests => 
    _tests.where((t) => t.status != TestStatus.completed).toList();
  
  // Get completed tests
  List<CustomTest> get completedTests => 
    _tests.where((t) => t.status == TestStatus.completed).toList();

  // Add a new test
  void addTest(CustomTest test) {
    _tests.add(test);
  }

  // Remove test by ID
  void removeTest(String testId) {
    _tests.removeWhere((t) => t.id == testId);
  }

  // Update existing test
  void updateTest(CustomTest updatedTest) {
    final index = _tests.indexWhere((t) => t.id == updatedTest.id);
    if (index != -1) {
      _tests[index] = updatedTest;
    }
  }

  // Get test by ID
  CustomTest? getTestById(String id) {
    try {
      return _tests.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear all tests
  void clearAll() {
    _tests.clear();
  }

  // Get test count
  int get testCount => _tests.length;
}

// Test Status Enum
enum TestStatus {
  upcoming,   // Test is scheduled for future
  ready,      // Test is ready to be taken
  completed,  // Test has been completed
}

// Main Test Model
class CustomTest {
  final String id;
  final String testName;
  final String subject;
  final List<String> chapters; // Chapter IDs
  final List<ChapterInfo> chapterTitles; // Full chapter info
  final int totalQuestions;
  final int duration; // in minutes
  final DateTime scheduledDate;
  final String scheduledTime; // HH:mm format
  final TestStatus status;
  final QuestionTypes questionTypes;
  final int? score; // Percentage (0-100)
  final Map<int, String>? userAnswers; // Question ID -> Answer
  final List<TestQuestion>? questions; // Generated questions
  final Map<int, int>? questionScores; // NEW: Question ID -> Score (0-100)
  final Map<int, Map<String, dynamic>>? questionEvaluations; // NEW: Question ID -> LLM evaluation data

  CustomTest({
    required this.id,
    required this.testName,
    required this.subject,
    required this.chapters,
    required this.chapterTitles,
    required this.totalQuestions,
    required this.duration,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.status,
    required this.questionTypes,
    this.score,
    this.userAnswers,
    this.questions,
    this.questionScores,
    this.questionEvaluations,
  });

  // Copy with method for updates
  CustomTest copyWith({
    String? id,
    String? testName,
    String? subject,
    List<String>? chapters,
    List<ChapterInfo>? chapterTitles,
    int? totalQuestions,
    int? duration,
    DateTime? scheduledDate,
    String? scheduledTime,
    TestStatus? status,
    QuestionTypes? questionTypes,
    int? score,
    Map<int, String>? userAnswers,
    List<TestQuestion>? questions,
    Map<int, int>? questionScores,
    Map<int, Map<String, dynamic>>? questionEvaluations,
  }) {
    return CustomTest(
      id: id ?? this.id,
      testName: testName ?? this.testName,
      subject: subject ?? this.subject,
      chapters: chapters ?? this.chapters,
      chapterTitles: chapterTitles ?? this.chapterTitles,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      duration: duration ?? this.duration,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      questionTypes: questionTypes ?? this.questionTypes,
      score: score ?? this.score,
      userAnswers: userAnswers ?? this.userAnswers,
      questions: questions ?? this.questions,
      questionScores: questionScores ?? this.questionScores,
      questionEvaluations: questionEvaluations ?? this.questionEvaluations,
    );
  }

  // Get subject colors
  Map<String, dynamic> getSubjectColors() {
    switch (subject) {
      case 'Science':
        return {'color': const Color(0xFF2D9F6B), 'bgColor': const Color(0xFFE8FCF1)};
      case 'Mathematics':
        return {'color': const Color(0xFF5B7FDB), 'bgColor': const Color(0xFFEEF2FF)};
      case 'English':
        return {'color': const Color(0xFFE8A855), 'bgColor': const Color(0xFFFFF4E1)};
      case 'Social Studies':
        return {'color': const Color(0xFFE17B9C), 'bgColor': const Color(0xFFFFE8EF)};
      default:
        return {'color': const Color(0xFF666666), 'bgColor': const Color(0xFFF5F5F5)};
    }
  }
}

// Chapter Information
class ChapterInfo {
  final String id;
  final String title;
  final int lessons;

  ChapterInfo({
    required this.id,
    required this.title,
    required this.lessons,
  });
}

// Question Types Configuration
class QuestionTypes {
  final bool mcqEnabled;
  final int mcqCount;
  final bool fillInBlanksEnabled;
  final int fillInBlanksCount;
  final bool oneWordEnabled;
  final int oneWordCount;
  final bool shortAnswerEnabled;
  final int shortAnswerCount;

  QuestionTypes({
    required this.mcqEnabled,
    required this.mcqCount,
    required this.fillInBlanksEnabled,
    required this.fillInBlanksCount,
    required this.oneWordEnabled,
    required this.oneWordCount,
    required this.shortAnswerEnabled,
    required this.shortAnswerCount,
  });

  int get totalQuestions {
    int total = 0;
    if (mcqEnabled) total += mcqCount;
    if (fillInBlanksEnabled) total += fillInBlanksCount;
    if (oneWordEnabled) total += oneWordCount;
    if (shortAnswerEnabled) total += shortAnswerCount;
    return total;
  }
}

// Individual Question Model
class TestQuestion {
  final int id;
  final String type; // 'mcq', 'fillInBlanks', 'oneWord', 'shortAnswer'
  final String question;
  final List<String>? options; // For MCQ
  final String correctAnswer;
  final String chapter;
  final String chapterTitle;

  TestQuestion({
    required this.id,
    required this.type,
    required this.question,
    this.options,
    required this.correctAnswer,
    required this.chapter,
    required this.chapterTitle,
  });

  // Get question type label
  String getTypeLabel() {
    switch (type) {
      case 'mcq':
        return 'Multiple Choice';
      case 'fillInBlanks':
        return 'Fill in the Blanks';
      case 'oneWord':
        return 'One Word / 1 Mark';
      case 'shortAnswer':
        return 'Short Answer';
      default:
        return type;
    }
  }

  // Get question type color
  Color getTypeColor() {
    switch (type) {
      case 'mcq':
        return const Color(0xFF3E68FF);
      case 'fillInBlanks':
        return const Color(0xFF00C2A8);
      case 'oneWord':
        return const Color(0xFFFFA500);
      case 'shortAnswer':
        return const Color(0xFFFF6B6B);
      default:
        return const Color(0xFF666666);
    }
  }
}
