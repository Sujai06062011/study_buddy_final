// FILE: lib/screens/quiz_screen.dart
// UPDATED: Tracks user answers for review

import 'package:flutter/material.dart';
import '../services/chapter_progress_service.dart';
import '../services/chapter_content_service.dart';
import '../services/auth_service.dart';
import 'quiz_results_screen.dart';
import 'progress_screen.dart';

class QuizScreen extends StatefulWidget {
  final String chapterTitle;
  final String subject;
  final int chapterNumber;

  const QuizScreen({
    Key? key,
    required this.chapterTitle,
    required this.subject,
    required this.chapterNumber,
  }) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final ChapterProgressService _progressService = ChapterProgressService();
  
  int currentQuestionIndex = 0;
  String? selectedAnswerIndex;
  int correctAnswersCount = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> questions = [];
  Map<int, String> userAnswers = {}; // NEW: Track user answers
  int _userGrade = 7;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final grade = AuthService.getCurrentUserGrade() ?? 7;
    setState(() => _userGrade = grade);

    final quizQuestions = await ChapterContentService.getQuizQuestions(
      grade: _userGrade,
      subject: widget.subject,
      chapterNumber: widget.chapterNumber,
    );

    if (mounted) {
      setState(() {
        if (quizQuestions != null && quizQuestions.isNotEmpty) {
          // Convert quiz format from JSON to internal format
          questions = quizQuestions.map((q) {
            final options = q['options'] as Map<String, dynamic>;
            return {
              'question': q['question'],
              'options': [
                options['A'],
                options['B'],
                options['C'],
                options['D'],
              ],
              'correctAnswer': _getCorrectAnswerIndex(q['correct_answer'] as String),
              'correctAnswerLetter': q['correct_answer'], // Store letter for display
            };
          }).toList();
        }
        _isLoading = false;
      });
    }
  }

  int _getCorrectAnswerIndex(String answer) {
    final answerMap = {'A': 0, 'B': 1, 'C': 2, 'D': 3};
    return answerMap[answer] ?? 0;
  }

  Future<void> _nextQuestion() async {
    if (selectedAnswerIndex == null) return;
    
    final question = questions[currentQuestionIndex];
    final selectedIndex = ['A', 'B', 'C', 'D'].indexOf(selectedAnswerIndex!);
    
    // Store user's answer
    userAnswers[currentQuestionIndex] = selectedAnswerIndex!;
    
    // Check if correct
    if (selectedIndex == question['correctAnswer']) {
      correctAnswersCount++;
    }
    
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswerIndex = null;
      });
    } else {
      await _progressService.markSectionComplete(
        widget.subject,
        widget.chapterNumber,
        'quiz',
      );
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QuizResultsScreen(
              correctAnswers: correctAnswersCount,
              totalQuestions: questions.length,
              chapterTitle: widget.chapterTitle,
              questions: questions, // Pass questions
              userAnswers: userAnswers, // Pass user answers
              onViewProgress: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const ProgressScreen()),
                );
              },
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF00CED1),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (questions.isEmpty) {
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
            'Take Quiz',
            style: TextStyle(color: Colors.black),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Quiz not available for this chapter.',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F1F1F),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Content will be added soon.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = questions[currentQuestionIndex];
    final progress = (currentQuestionIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFF00CED1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Question ${currentQuestionIndex + 1}/${questions.length}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.white.withOpacity(0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),

          const SizedBox(height: 40),

          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question['question'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),

                  const SizedBox(height: 32),

                  Expanded(
                    child: ListView.builder(
                      itemCount: (question['options'] as List).length,
                      itemBuilder: (context, index) {
                        final optionLabel = ['A', 'B', 'C', 'D'][index];
                        final isSelected = selectedAnswerIndex == optionLabel;
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedAnswerIndex = optionLabel;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFE8F4FF)
                                    : const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF4E7FFF)
                                      : const Color(0xFFE5E7EB),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF4E7FFF)
                                            : const Color(0xFFD1D5DB),
                                        width: 2,
                                      ),
                                      color: isSelected
                                          ? const Color(0xFF4E7FFF)
                                          : Colors.transparent,
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.circle,
                                            size: 12,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      question['options'][index],
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: const Color(0xFF1F1F1F),
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: selectedAnswerIndex != null ? _nextQuestion : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedAnswerIndex != null
                            ? const Color(0xFF4E7FFF)
                            : const Color(0xFFD1D5DB),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        currentQuestionIndex < questions.length - 1
                            ? 'Next Question'
                            : 'Finish Quiz',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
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
