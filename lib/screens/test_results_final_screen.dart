// FILE: lib/screens/test_results_final_screen.dart

import 'package:flutter/material.dart';
import '../services/test_manager.dart';
import 'review_answers_screen.dart';

class TestResultsFinalScreen extends StatelessWidget {
  final CustomTest test;
  final int timeSpent; // in seconds
  final int correctAnswers;

  const TestResultsFinalScreen({
    Key? key,
    required this.test,
    required this.timeSpent,
    required this.correctAnswers,
  }) : super(key: key);

  String formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins}m ${secs}s';
  }

  Map<String, dynamic> getScoreData(int score) {
    if (score >= 75) {
      return {
        'message': 'Great Job! 🎉',
        'emoji': '🏆',
        'color': const Color(0xFF00C2A8),
        'bgColor': const Color(0xFFE8FCF1),
      };
    } else if (score >= 50) {
      return {
        'message': 'Good Effort! 💪',
        'emoji': '🏆',
        'color': const Color(0xFFFFA500),
        'bgColor': const Color(0xFFFFF4E1),
      };
    } else {
      return {
        'message': 'Need More Practice 📚',
        'emoji': '🏆',
        'color': const Color(0xFFFF6B6B),
        'bgColor': const Color(0xFFFFE8E8),
      };
    }
  }

  int _getCorrectCountByType(String questionType) {
    if (test.questions == null || test.userAnswers == null) return 0;
    
    int correct = 0;
    for (var question in test.questions!) {
      if (question.type == questionType) {
        final userAnswer = test.userAnswers![question.id];
        if (userAnswer != null && userAnswer.trim().isNotEmpty) {
          if (userAnswer.trim().toLowerCase() == question.correctAnswer.trim().toLowerCase()) {
            correct++;
          }
        }
      }
    }
    return correct;
  }

  @override
  Widget build(BuildContext context) {
    final score = test.score ?? 0;
    final scoreData = getScoreData(score);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Trophy Icon
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: scoreData['bgColor'],
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          scoreData['emoji'],
                          style: const TextStyle(fontSize: 48),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Score Message
                    Text(
                      scoreData['message'],
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: scoreData['color'],
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      test.testName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF222222),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      test.subject,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666666),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 32),

                    // Score Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Your Score',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: scoreData['bgColor'],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '$score%',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: scoreData['color'],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '$correctAnswers out of ${test.totalQuestions} correct',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Correct',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$correctAnswers',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.cancel,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Incorrect',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${test.totalQuestions - correctAnswers}',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.access_time, color: Colors.white, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Time Taken',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  formatTime(timeSpent),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Performance by Type
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.bar_chart, color: Color(0xFF3E68FF), size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Performance by Type',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF222222),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (test.questionTypes.mcqEnabled)
                            _buildTypeRow(
                              'Multiple Choice',
                              _getCorrectCountByType('mcq'),
                              test.questionTypes.mcqCount,
                              const Color(0xFF3E68FF),
                            ),
                          if (test.questionTypes.fillInBlanksEnabled)
                            _buildTypeRow(
                              'Fill in the Blanks',
                              _getCorrectCountByType('fillInBlanks'),
                              test.questionTypes.fillInBlanksCount,
                              const Color(0xFF00C2A8),
                            ),
                          if (test.questionTypes.oneWordEnabled)
                            _buildTypeRow(
                              'One Word / 1 Mark',
                              _getCorrectCountByType('oneWord'),
                              test.questionTypes.oneWordCount,
                              const Color(0xFFFFA500),
                            ),
                          if (test.questionTypes.shortAnswerEnabled)
                            _buildTypeRow(
                              'Short Answer',
                              _getCorrectCountByType('shortAnswer'),
                              test.questionTypes.shortAnswerCount,
                              const Color(0xFFFF6B6B),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Encouragement Message
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1CC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFE8A855),
                        ),
                      ),
                      child: Text(
                        score >= 75
                            ? 'Keep practicing! 🎉 and try again. You\'ll do better next time!'
                            : 'Keep practicing! 📚 and try again. You\'ll do better next time!',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF222222),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: SafeArea(
                child: Column(
                  children: [
                    // Review Answers Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReviewAnswersScreen(test: test),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3E68FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Review Answers',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Back to Dashboard Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3E68FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.home, size: 20, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'Back to Dashboard',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeRow(String type, int correct, int total, Color color) {
    final percentage = total > 0 ? ((correct / total) * 100).round() : 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              type,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
          ),
          Row(
            children: [
              Text(
                '$correct/$total',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF222222),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$percentage%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
