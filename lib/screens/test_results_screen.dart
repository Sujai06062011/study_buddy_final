// FILE: lib/screens/test_results_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/test_manager.dart';
import 'review_answers_screen.dart';

class TestResultsScreen extends StatelessWidget {
  final CustomTest test;
  final int timeSpent; // in seconds
  final int correctAnswers;

  const TestResultsScreen({
    Key? key,
    required this.test,
    required this.timeSpent,
    required this.correctAnswers,
  }) : super(key: key);

  String formatDate(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }

  String formatTime(String timeStr) {
    final parts = timeStr.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'AM' : 'PM';
    final displayHour = hour > 12 ? hour - 12 : hour == 0 ? 12 : hour;
    return '$displayHour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final score = test.score ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Test Results',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Purple Card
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              test.testName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: score >= 75
                                    ? const Color(0xFFE8FCF1)
                                    : score >= 50
                                        ? const Color(0xFFFFF4E1)
                                        : const Color(0xFFFFE8E8),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$score%',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: score >= 75
                                      ? const Color(0xFF00C2A8)
                                      : score >= 50
                                          ? const Color(0xFFFFA500)
                                          : const Color(0xFFFF6B6B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          test.subject,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildInfoRow(
                          Icons.description,
                          'Chapters',
                          '${test.chapters.length} selected',
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          Icons.quiz,
                          'Total Questions',
                          '${test.totalQuestions} questions',
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          Icons.access_time,
                          'Duration',
                          '${test.duration} minutes',
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          Icons.calendar_today,
                          'Completed On',
                          '${formatDate(test.scheduledDate)} at ${formatTime(test.scheduledTime)}',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Selected Chapters
                  const Text(
                    'Selected Chapters',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...test.chapterTitles.map((chapter) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Chapter ${chapter.id}: ${chapter.title}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF222222),
                        ),
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 24),

                  // Question Breakdown
                  const Text(
                    'Question Breakdown',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        if (test.questionTypes.mcqEnabled)
                          _buildQuestionTypeRow(
                            'Multiple Choice',
                            test.questionTypes.mcqCount,
                            const Color(0xFF3E68FF),
                          ),
                        if (test.questionTypes.fillInBlanksEnabled)
                          _buildQuestionTypeRow(
                            'Fill in the Blanks',
                            test.questionTypes.fillInBlanksCount,
                            const Color(0xFF00C2A8),
                          ),
                        if (test.questionTypes.oneWordEnabled)
                          _buildQuestionTypeRow(
                            'One Word / 1 Mark',
                            test.questionTypes.oneWordCount,
                            const Color(0xFFFFA500),
                          ),
                        if (test.questionTypes.shortAnswerEnabled)
                          _buildQuestionTypeRow(
                            'Short Answer',
                            test.questionTypes.shortAnswerCount,
                            const Color(0xFFFF6B6B),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Review Answers Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SafeArea(
              child: SizedBox(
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionTypeRow(String type, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            type,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF666666),
            ),
          ),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
