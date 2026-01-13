// FILE: lib/screens/review_answers_screen.dart
// UPDATED: Now shows LLM evaluation data for One Word and Short Answer questions

import 'package:flutter/material.dart';
import '../services/test_manager.dart';

class ReviewAnswersScreen extends StatefulWidget {
  final CustomTest test;

  const ReviewAnswersScreen({
    Key? key,
    required this.test,
  }) : super(key: key);

  @override
  State<ReviewAnswersScreen> createState() => _ReviewAnswersScreenState();
}

class _ReviewAnswersScreenState extends State<ReviewAnswersScreen> {
  int currentQuestionIndex = 0;

  // UPDATED: Check if answer is correct using LLM scores
  bool _isAnswerCorrect(TestQuestion question) {
    // Check if we have LLM evaluation data (for OW/SA questions)
    if (widget.test.questionScores != null && 
        widget.test.questionScores!.containsKey(question.id)) {
      final score = widget.test.questionScores![question.id]!;
      return score >= 60; // 60% is passing
    }
    
    // Fallback to string comparison for MCQ/FIB
    final userAnswer = widget.test.userAnswers?[question.id];
    if (userAnswer == null || userAnswer.trim().isEmpty) {
      return false;
    }
    
    return userAnswer.trim().toLowerCase() == 
           question.correctAnswer.trim().toLowerCase();
  }

  // UPDATED: Get correct answer or suggested answer from LLM
  String _getCorrectAnswer(TestQuestion question) {
    // For LLM-evaluated questions, show suggested answer
    if (widget.test.questionEvaluations != null && 
        widget.test.questionEvaluations!.containsKey(question.id)) {
      final evaluation = widget.test.questionEvaluations![question.id]!;
      return evaluation['suggested_answer'] ?? 'N/A';
    }
    
    // For MCQ/FIB, show the correct answer from JSON
    if (question.correctAnswer.isNotEmpty) {
      return question.correctAnswer;
    }
    
    return 'N/A';
  }

  // UPDATED: Get question score
  int _getQuestionScore(TestQuestion question) {
    if (widget.test.questionScores != null && 
        widget.test.questionScores!.containsKey(question.id)) {
      return widget.test.questionScores![question.id]!;
    }
    
    // Fallback: 100 or 0
    return _isAnswerCorrect(question) ? 100 : 0;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.test.questions == null || widget.test.questions!.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Review Answers'),
        ),
        body: const Center(
          child: Text('No questions to review'),
        ),
      );
    }

    final questions = widget.test.questions!;
    final currentQuestion = questions[currentQuestionIndex];
    final userAnswer = widget.test.userAnswers?[currentQuestion.id] ?? '';
    final isCorrect = _isAnswerCorrect(currentQuestion);
    final correctAnswer = _getCorrectAnswer(currentQuestion);
    final questionScore = _getQuestionScore(currentQuestion);

    // Calculate correct count
    int correctCount = 0;
    for (var q in questions) {
      if (_isAnswerCorrect(q)) {
        correctCount++;
      }
    }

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
          'Review Answers',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Performance Header
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Performance',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF999999),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$correctCount/${questions.length} Correct',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${widget.test.score ?? 0}%',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFA500),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question Type & Chapter
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: currentQuestion.getTypeColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          currentQuestion.getTypeLabel(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: currentQuestion.getTypeColor(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Ch. ${currentQuestion.chapter}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3E68FF),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Question Number and Title
                  Text(
                    'Question ${currentQuestionIndex + 1} of ${questions.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999999),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentQuestion.chapterTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00C2A8),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Question Text
                  Text(
                    currentQuestion.question,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF222222),
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Your Answer Section
                  const Text(
                    'Your Answer',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isCorrect 
                          ? const Color(0xFFE8FCF1)
                          : (questionScore >= 40 && questionScore < 60)
                              ? const Color(0xFFFFF4E1)
                              : const Color(0xFFFFE8E8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCorrect
                            ? const Color(0xFF00C2A8)
                            : (questionScore >= 40 && questionScore < 60)
                                ? const Color(0xFFFFA500)
                                : const Color(0xFFFF6B6B),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            userAnswer.isEmpty ? 'No answer provided' : userAnswer,
                            style: TextStyle(
                              fontSize: 15,
                              color: const Color(0xFF222222),
                              fontStyle: userAnswer.isEmpty ? FontStyle.italic : FontStyle.normal,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          isCorrect 
                              ? Icons.check_circle
                              : (questionScore >= 40 && questionScore < 60)
                                  ? Icons.remove_circle
                                  : Icons.cancel,
                          color: isCorrect
                              ? const Color(0xFF00C2A8)
                              : (questionScore >= 40 && questionScore < 60)
                                  ? const Color(0xFFFFA500)
                                  : const Color(0xFFFF6B6B),
                          size: 24,
                        ),
                      ],
                    ),
                  ),

                  // Show score badge for partial credit
                  if (questionScore > 0 && questionScore < 100)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: questionScore >= 60
                                  ? const Color(0xFF00C2A8)
                                  : const Color(0xFFFFA500),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Score: $questionScore%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            questionScore >= 60 ? 'Partial Credit' : 'Needs Improvement',
                            style: TextStyle(
                              fontSize: 12,
                              color: questionScore >= 60
                                  ? const Color(0xFF00C2A8)
                                  : const Color(0xFFFFA500),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Correct Answer Section
                  const Text(
                    'Correct Answer',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8FCF1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF00C2A8),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            correctAnswer,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF222222),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF00C2A8),
                          size: 24,
                        ),
                      ],
                    ),
                  ),

                  // LLM Feedback Section (for OW/SA questions)
                  if (widget.test.questionEvaluations != null && 
                      widget.test.questionEvaluations!.containsKey(currentQuestion.id))
                    _buildLLMFeedback(currentQuestion.id),
                ],
              ),
            ),
          ),

          // Navigation
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Question Number Indicators
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: questions.length,
                      itemBuilder: (context, index) {
                        final q = questions[index];
                        final qIsCorrect = _isAnswerCorrect(q);
                        final qScore = _getQuestionScore(q);
                        
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => currentQuestionIndex = index),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: index == currentQuestionIndex
                                    ? const Color(0xFF3E68FF)
                                    : qIsCorrect
                                        ? const Color(0xFF00C2A8)
                                        : (qScore >= 40 && qScore < 60)
                                            ? const Color(0xFFFFA500)
                                            : const Color(0xFFFF6B6B),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Previous/Next Buttons
                  Row(
                    children: [
                      if (currentQuestionIndex > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() => currentQuestionIndex--);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF3E68FF)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.arrow_back, size: 16),
                                SizedBox(width: 4),
                                Text('Previous'),
                              ],
                            ),
                          ),
                        ),
                      if (currentQuestionIndex > 0) const SizedBox(width: 12),
                      if (currentQuestionIndex < questions.length - 1)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() => currentQuestionIndex++);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3E68FF),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Next'),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward, size: 16),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLLMFeedback(int questionId) {
    final evaluation = widget.test.questionEvaluations![questionId]!;
    
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: Color(0xFF3E68FF)),
              SizedBox(width: 8),
              Text(
                'AI Evaluation',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3E68FF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Feedback
          Text(
            evaluation['feedback'] ?? '',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF222222),
              height: 1.5,
            ),
          ),
          
          // Correct concepts (if any)
          if (evaluation['correct_concepts'] != null && 
              evaluation['correct_concepts'].toString().isNotEmpty &&
              evaluation['correct_concepts'] != 'None identified')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle, size: 16, color: Color(0xFF00C2A8)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Correct: ${evaluation['correct_concepts']}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF00C2A8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          
          // Missing concepts (if any)
          if (evaluation['missing_concepts'] != null && 
              evaluation['missing_concepts'].toString().isNotEmpty &&
              evaluation['missing_concepts'] != 'Unable to determine')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Color(0xFFFFA500)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Missing: ${evaluation['missing_concepts']}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFFFA500),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
