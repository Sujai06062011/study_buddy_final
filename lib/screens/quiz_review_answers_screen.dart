// FILE: lib/screens/quiz_review_answers_screen.dart
// NEW: Review screen for quiz answers

import 'package:flutter/material.dart';

class QuizReviewAnswersScreen extends StatefulWidget {
  final List<Map<String, dynamic>> questions;
  final Map<int, String> userAnswers;
  final int correctAnswers;
  final int totalQuestions;
  final String chapterTitle;

  const QuizReviewAnswersScreen({
    Key? key,
    required this.questions,
    required this.userAnswers,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  State<QuizReviewAnswersScreen> createState() => _QuizReviewAnswersScreenState();
}

class _QuizReviewAnswersScreenState extends State<QuizReviewAnswersScreen> {
  int currentQuestionIndex = 0;
  final ScrollController _scrollController = ScrollController(); // NEW: For auto-scrolling

  @override
  void dispose() {
    _scrollController.dispose(); // Clean up controller
    super.dispose();
  }

  // NEW: Auto-scroll to current question (only when needed)
  void _scrollToCurrentQuestion() {
    if (!_scrollController.hasClients) return;
    
    // Calculate the position of the current question
    const double itemWidth = 48.0; // 40 width + 8 padding
    final double targetPosition = currentQuestionIndex * itemWidth;
    
    // Get the current scroll position and viewport width
    final double currentPosition = _scrollController.offset;
    final double viewportWidth = _scrollController.position.viewportDimension;
    
    // Check if the current question is already visible in the viewport
    final bool isVisible = targetPosition >= currentPosition && 
                          targetPosition <= (currentPosition + viewportWidth - itemWidth);
    
    // Only scroll if the question is not visible
    if (!isVisible) {
      // Center the question in the viewport
      final double centerPosition = targetPosition - (viewportWidth / 2) + (itemWidth / 2);
      
      _scrollController.animateTo(
        centerPosition.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _isAnswerCorrect(int questionIndex) {
    final question = widget.questions[questionIndex];
    final userAnswer = widget.userAnswers[questionIndex];
    
    if (userAnswer == null) return false;
    
    final userAnswerIndex = ['A', 'B', 'C', 'D'].indexOf(userAnswer);
    return userAnswerIndex == question['correctAnswer'];
  }

  String _getUserAnswerText(int questionIndex) {
    final question = widget.questions[questionIndex];
    final userAnswer = widget.userAnswers[questionIndex];
    
    if (userAnswer == null) return 'No answer provided';
    
    final userAnswerIndex = ['A', 'B', 'C', 'D'].indexOf(userAnswer);
    return question['options'][userAnswerIndex];
  }

  String _getCorrectAnswerText(int questionIndex) {
    final question = widget.questions[questionIndex];
    final correctIndex = question['correctAnswer'];
    return question['options'][correctIndex];
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.questions[currentQuestionIndex];
    final isCorrect = _isAnswerCorrect(currentQuestionIndex);
    final userAnswerText = _getUserAnswerText(currentQuestionIndex);
    final correctAnswerText = _getCorrectAnswerText(currentQuestionIndex);
    final percentage = (widget.correctAnswers / widget.totalQuestions * 100).round();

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
                      '${widget.correctAnswers}/${widget.totalQuestions} Correct',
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
                    '$percentage%',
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
                  // Question Type Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E68FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Multiple Choice',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3E68FF),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Question Number
                  Text(
                    'Question ${currentQuestionIndex + 1} of ${widget.questions.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999999),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.chapterTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00C2A8),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Question Text
                  Text(
                    currentQuestion['question'],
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
                          : const Color(0xFFFFE8E8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCorrect
                            ? const Color(0xFF00C2A8)
                            : const Color(0xFFFF6B6B),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            userAnswerText,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF222222),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          isCorrect ? Icons.check_circle : Icons.cancel,
                          color: isCorrect
                              ? const Color(0xFF00C2A8)
                              : const Color(0xFFFF6B6B),
                          size: 24,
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
                            correctAnswerText,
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
                      controller: _scrollController, // NEW: Attach scroll controller
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.questions.length,
                      itemBuilder: (context, index) {
                        final qIsCorrect = _isAnswerCorrect(index);
                        
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              setState(() => currentQuestionIndex = index);
                              _scrollToCurrentQuestion(); // NEW: Auto-scroll on tap
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: index == currentQuestionIndex
                                    ? const Color(0xFF3E68FF)
                                    : qIsCorrect
                                        ? const Color(0xFF00C2A8)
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
                              _scrollToCurrentQuestion(); // NEW: Auto-scroll on previous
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
                      if (currentQuestionIndex < widget.questions.length - 1)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() => currentQuestionIndex++);
                              _scrollToCurrentQuestion(); // NEW: Auto-scroll on next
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
}
