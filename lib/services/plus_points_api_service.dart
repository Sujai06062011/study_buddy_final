// FILE: lib/services/plus_points_api_service.dart
// UPDATED: Works with both Local Flask and Firebase Cloud Functions

import 'dart:convert';
import 'package:http/http.dart' as http;

class PlusPointsApiService {
  // CONFIGURATION: Switch between local and Firebase
  static const bool USE_FIREBASE = true;  // Change to false to use local server
  
  // Local Flask server URL
  static const String LOCAL_URL = 'http://127.0.0.1:5001/api';
  
  // Firebase Cloud Function URL
  // TODO: Replace with your actual Firebase function URL after deployment
  static const String FIREBASE_URL = 'https://us-central1-studybudypoc.cloudfunctions.net';
  
  // Select URL based on configuration
  static String get BASE_URL => USE_FIREBASE ? FIREBASE_URL : LOCAL_URL;
  static String get ENDPOINT => USE_FIREBASE ? '/evaluate_plus_points' : '/evaluate';
  
  /// Evaluates user's answer for Plus Points
  /// Works with both local Flask server and Firebase Cloud Functions
  static Future<PlusPointsEvaluationResponse> evaluateAnswer({
    required String grade,
    required String subject,
    required String chapter,
    required String chapterName,
    required List<String> selectedTopics,
    required String userAnswer,
  }) async {
    try {
      final requestBody = {
        "grade": grade,
        "subject": subject,
        "chapter": chapter,
        "chapter_name": chapterName,
        "sub_topic_id_list": selectedTopics,
        "user_answer": userAnswer,
      };

      final fullUrl = '$BASE_URL$ENDPOINT';
      print('🔗 API Mode: ${USE_FIREBASE ? "FIREBASE" : "LOCAL"}');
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
        return PlusPointsEvaluationResponse.fromJson(data);
      } else {
        throw Exception('Failed to evaluate answer: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error calling evaluation API: $e');
      throw Exception('Error calling evaluation API: $e');
    }
  }

  /// Mock/Dummy evaluation for testing (when backend is not ready)
  static Future<PlusPointsEvaluationResponse> evaluateAnswerMock({
    required String grade,
    required String subject,
    required String chapter,
    required String chapterName,
    required List<String> selectedTopics,
    required String userAnswer,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    print('🎭 Mock API Call');
    print('Grade: $grade, Subject: $subject, Chapter: $chapter');
    print('Chapter Name: $chapterName');
    print('Topics: $selectedTopics');
    print('Answer length: ${userAnswer.length} characters');

    // Calculate score based on answer length (simple mock logic)
    final wordCount = userAnswer.trim().split(RegExp(r'\s+')).length;
    final baseScore = _calculateMockScore(wordCount);

    // Generate mock topic-wise feedback
    List<TopicEvaluation> topicEvaluations = selectedTopics.map((topicId) {
      final topicScore = baseScore + (topicId.hashCode % 20) - 10;
      return TopicEvaluation(
        topic: '$topicId Topic Name',
        score: topicScore.clamp(0, 100),
        missing: wordCount < 50 ? "Missed detailed explanation of key concepts" : "None",
        incomplete: wordCount < 80 ? "Could elaborate more on the process" : "None",
        incorrect: "None",
        feedback: _generateMockTopicFeedback(topicScore, topicId),
      );
    }).toList();

    final averageScore = topicEvaluations.isEmpty 
        ? baseScore 
        : topicEvaluations.map((t) => t.score).reduce((a, b) => a + b) ~/ topicEvaluations.length;

    return PlusPointsEvaluationResponse(
      overallScore: averageScore,
      grade: _getGrade(averageScore),
      topics: topicEvaluations,
      summaryFeedback: _generateMockSummaryFeedback(averageScore, wordCount),
    );
  }

  static int _calculateMockScore(int wordCount) {
    if (wordCount < 20) return 30;
    if (wordCount < 50) return 50;
    if (wordCount < 80) return 65;
    if (wordCount < 120) return 78;
    if (wordCount < 150) return 85;
    return 92;
  }

  static String _getGrade(int score) {
    if (score >= 90) return 'Excellent';
    if (score >= 75) return 'Good';
    if (score >= 60) return 'Average';
    if (score >= 40) return 'Below Average';
    return 'Needs Improvement';
  }

  static String _generateMockTopicFeedback(int score, String topicId) {
    if (score >= 80) {
      return "Excellent understanding of $topicId! You've explained the concepts clearly.";
    } else if (score >= 60) {
      return "Good grasp of $topicId, but could use more details and examples.";
    } else {
      return "Your explanation of $topicId needs improvement. Review the key concepts.";
    }
  }

  static String _generateMockSummaryFeedback(int score, int wordCount) {
    if (score >= 80 && wordCount >= 100) {
      return "Excellent work! You've demonstrated strong understanding with detailed explanations.";
    } else if (score >= 60) {
      return "Good effort! To improve, add more specific examples and details.";
    } else if (wordCount < 50) {
      return "Your answer is too brief. Try to explain concepts in more detail with examples.";
    } else {
      return "Keep practicing! Review the key concepts and try to explain them more clearly.";
    }
  }
}

/// Model class for Plus Points Evaluation Response
class PlusPointsEvaluationResponse {
  final int overallScore;
  final String grade;
  final List<TopicEvaluation> topics;
  final String summaryFeedback;

  PlusPointsEvaluationResponse({
    required this.overallScore,
    required this.grade,
    required this.topics,
    required this.summaryFeedback,
  });

  factory PlusPointsEvaluationResponse.fromJson(Map<String, dynamic> json) {
    return PlusPointsEvaluationResponse(
      overallScore: json['overall_score'] as int,
      grade: json['grade'] as String,
      topics: (json['topics'] as List)
          .map((t) => TopicEvaluation.fromJson(t))
          .toList(),
      summaryFeedback: json['summary_feedback'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overall_score': overallScore,
      'grade': grade,
      'topics': topics.map((t) => t.toJson()).toList(),
      'summary_feedback': summaryFeedback,
    };
  }
}

/// Model class for individual topic evaluation
class TopicEvaluation {
  final String topic;
  final int score;
  final String missing;
  final String incomplete;
  final String incorrect;
  final String feedback;

  TopicEvaluation({
    required this.topic,
    required this.score,
    required this.missing,
    required this.incomplete,
    required this.incorrect,
    required this.feedback,
  });

  factory TopicEvaluation.fromJson(Map<String, dynamic> json) {
    return TopicEvaluation(
      topic: json['topic'] as String,
      score: json['score'] as int,
      missing: json['missing'] as String? ?? '',
      incomplete: json['incomplete'] as String? ?? '',
      incorrect: json['incorrect'] as String? ?? '',
      feedback: json['feedback'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'score': score,
      'missing': missing,
      'incomplete': incomplete,
      'incorrect': incorrect,
      'feedback': feedback,
    };
  }
}
