// FILE: lib/screens/quiz_results_screen.dart
// UPDATED: Changed "View Progress" to "Review Answers"

import 'package:flutter/material.dart';
import '../services/achievement_service.dart';
import 'quiz_review_answers_screen.dart';

class QuizResultsScreen extends StatefulWidget {
  final int correctAnswers;
  final int totalQuestions;
  final String chapterTitle;
  final List<Map<String, dynamic>> questions; // NEW
  final Map<int, String> userAnswers; // NEW
  final VoidCallback? onViewProgress;

  const QuizResultsScreen({
    Key? key,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.chapterTitle,
    required this.questions, // NEW
    required this.userAnswers, // NEW
    this.onViewProgress,
  }) : super(key: key);

  @override
  State<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends State<QuizResultsScreen> {
  final AchievementService _achievementService = AchievementService();
  bool _rewardsAwarded = false;

  @override
  void initState() {
    super.initState();
    // Award achievements after showing results
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted && !_rewardsAwarded) {
        _awardQuizAchievements();
      }
    });
  }

  Future<void> _awardQuizAchievements() async {
    if (!mounted) return;
    
    setState(() => _rewardsAwarded = true);
    
    // Calculate score
    final score = (widget.correctAnswers / widget.totalQuestions * 100).toInt();
    
    // Calculate points (max 10 per quiz)
    final pointsEarned = (score / 100 * 10).round();
    
    // Custom message based on score
    String message = 'Good Job!';
    if (score == 100) {
      message = 'Perfect Score! 🎯';
    } else if (score >= 80) {
      message = 'Excellent Work! ⭐';
    } else if (score >= 60) {
      message = 'Well Done! 👍';
    } else if (score >= 40) {
      message = 'Keep Trying! 💪';
    }
    
    // Award points - shows points modal
    await _achievementService.awardPoints(pointsEarned, context, message: message);
    
    // Track quiz completion - checks for badges
    await _achievementService.trackQuizCompletion(score, context);
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (widget.correctAnswers / widget.totalQuestions * 100).round();
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5).withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Title
            const Text(
              'Great Job!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),

            const SizedBox(height: 12),

            // Score Text
            Text(
              'You scored ${widget.correctAnswers} out of ${widget.totalQuestions} questions correctly',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF6B7280),
              ),
            ),

            const SizedBox(height: 40),

            // Score Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Score',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4E7FFF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      minHeight: 12,
                      backgroundColor: const Color(0xFFE5E7EB),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF4E7FFF),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // UPDATED: Review Answers Button (was "View Progress")
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizReviewAnswersScreen(
                        questions: widget.questions,
                        userAnswers: widget.userAnswers,
                        correctAnswers: widget.correctAnswers,
                        totalQuestions: widget.totalQuestions,
                        chapterTitle: widget.chapterTitle,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4E7FFF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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

            // Back to Chapter Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(
                    color: Color(0xFF4E7FFF),
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Back to Chapter',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4E7FFF),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
