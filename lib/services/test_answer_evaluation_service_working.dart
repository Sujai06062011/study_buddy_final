// FILE: lib/services/test_answer_evaluation_service.dart
// NEW: Dedicated service for evaluating test answers (separate from Plus Points)

import 'dart:convert';
import 'package:http/http.dart' as http;

class TestAnswerEvaluationService {
  // CONFIGURATION: Switch between local and Firebase
  static const bool USE_FIREBASE = true;
  
  // Firebase Cloud Function URL
  static const String FIREBASE_URL = 'https://us-central1-studybudypoc.cloudfunctions.net';
  
  // Local server URL (for testing)
  static const String LOCAL_URL = 'http://127.0.0.1:5001/api';
  
  // Select URL based on configuration
  static String get BASE_URL => USE_FIREBASE ? FIREBASE_URL : LOCAL_URL;
  static String get ENDPOINT => USE_FIREBASE ? '/evaluate_test_answer' : '/evaluate_test';
  
  /// Evaluates a single test answer using LLM
  /// Returns evaluation with score, feedback, and suggested answer
  static Future<TestAnswerEvaluation> evaluateAnswer({
    required String question,
    required String userAnswer,
    required String questionType, // 'one_word' or 'short_answer'
    required String chapterName,
    String subject = 'Science',
    String grade = 'Grade 7',
  }) async {
    try {
      final requestBody = {
        "question": question,
        "user_answer": userAnswer,
        "question_type": questionType,
        "chapter_name": chapterName,
        "subject": subject,
        "grade": grade,
      };

      final fullUrl = '$BASE_URL$ENDPOINT';
      print('🔗 Test Evaluation API Mode: ${USE_FIREBASE ? "FIREBASE" : "LOCAL"}');
      print('📡 API Request to: $fullUrl');
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📊 API Response Status: ${response.statusCode}');
      print('📄 API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return TestAnswerEvaluation.fromJson(data);
      } else {
        throw Exception('Failed to evaluate answer: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error calling test evaluation API: $e');
      throw Exception('Error calling test evaluation API: $e');
    }
  }

  /// Mock evaluation for testing without backend
  static Future<TestAnswerEvaluation> evaluateAnswerMock({
    required String question,
    required String userAnswer,
    required String questionType,
    required String chapterName,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    print('🎭 Mock Test Evaluation');
    print('Question: $question');
    print('Answer: $userAnswer');
    print('Type: $questionType');

    // Simple mock scoring based on answer length
    final wordCount = userAnswer.trim().split(RegExp(r'\s+')).length;
    
    int score;
    String feedback;
    String correctConcepts;
    String missingConcepts;
    
    if (questionType == 'one_word') {
      if (wordCount >= 1 && wordCount <= 3) {
        score = 75;
        correctConcepts = 'Concise answer provided';
        missingConcepts = 'None';
        feedback = 'Good answer! Brief and to the point.';
      } else if (wordCount > 3) {
        score = 50;
        correctConcepts = 'Relevant information included';
        missingConcepts = 'Answer should be more concise';
        feedback = 'Try to be more concise - one word or short phrase expected.';
      } else {
        score = 0;
        correctConcepts = 'None';
        missingConcepts = 'No answer provided';
        feedback = 'Please provide an answer.';
      }
    } else {
      // short_answer
      if (wordCount >= 15) {
        score = 85;
        correctConcepts = 'Detailed explanation, multiple concepts covered';
        missingConcepts = 'None';
        feedback = 'Excellent detailed answer!';
      } else if (wordCount >= 10) {
        score = 70;
        correctConcepts = 'Good explanation provided';
        missingConcepts = 'Could include more details';
        feedback = 'Good answer! Add more details to make it complete.';
      } else if (wordCount >= 5) {
        score = 50;
        correctConcepts = 'Basic understanding shown';
        missingConcepts = 'Lacks sufficient explanation';
        feedback = 'Your answer is too brief. Explain in 2-3 sentences.';
      } else {
        score = 20;
        correctConcepts = 'Minimal information';
        missingConcepts = 'Key concepts and explanation';
        feedback = 'Please provide a more detailed answer.';
      }
    }

    return TestAnswerEvaluation(
      score: score,
      correctConcepts: correctConcepts,
      missingConcepts: missingConcepts,
      feedback: feedback,
      suggestedAnswer: 'This is a mock suggested answer for: $question',
      question: question,
      userAnswer: userAnswer,
      questionType: questionType,
    );
  }
}

/// Model class for Test Answer Evaluation Response
class TestAnswerEvaluation {
  final int score;
  final String correctConcepts;
  final String missingConcepts;
  final String feedback;
  final String suggestedAnswer;
  final String question;
  final String userAnswer;
  final String questionType;

  TestAnswerEvaluation({
    required this.score,
    required this.correctConcepts,
    required this.missingConcepts,
    required this.feedback,
    required this.suggestedAnswer,
    required this.question,
    required this.userAnswer,
    required this.questionType,
  });

  factory TestAnswerEvaluation.fromJson(Map<String, dynamic> json) {
    return TestAnswerEvaluation(
      score: json['score'] as int,
      correctConcepts: json['correct_concepts'] as String? ?? '',
      missingConcepts: json['missing_concepts'] as String? ?? '',
      feedback: json['feedback'] as String,
      suggestedAnswer: json['suggested_answer'] as String? ?? '',
      question: json['question'] as String? ?? '',
      userAnswer: json['user_answer'] as String? ?? '',
      questionType: json['question_type'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'correct_concepts': correctConcepts,
      'missing_concepts': missingConcepts,
      'feedback': feedback,
      'suggested_answer': suggestedAnswer,
      'question': question,
      'user_answer': userAnswer,
      'question_type': questionType,
    };
  }
}
