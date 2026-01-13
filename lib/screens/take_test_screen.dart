// FILE: lib/screens/take_test_screen.dart
// UPDATED: Now uses dedicated test answer evaluation service

import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../services/test_manager.dart';
import '../services/firebase_storage_service.dart';
import '../services/test_answer_evaluation_service.dart';
import 'test_results_final_screen.dart';

class TakeTestScreen extends StatefulWidget {
  final CustomTest test;

  const TakeTestScreen({
    Key? key,
    required this.test,
  }) : super(key: key);

  @override
  State<TakeTestScreen> createState() => _TakeTestScreenState();
}

class _TakeTestScreenState extends State<TakeTestScreen> {
  final FirebaseStorageService _storageService = FirebaseStorageService();
  
  // Question loading state
  bool isLoadingQuestions = true;
  String? loadingError;
  
  // Evaluation state (NEW)
  bool isEvaluating = false;
  
  // Test state
  int currentQuestionIndex = 0;
  Map<int, String> answers = {};
  Map<int, int> questionScores = {}; // NEW: Store individual question scores
  Map<int, Map<String, dynamic>> questionEvaluations = {}; // NEW: Store LLM evaluation data
  int timeRemaining = 0;
  Timer? timer;
  bool showSubmitConfirm = false;
  Set<int> flaggedQuestions = {};
  List<TestQuestion> questions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestionsFromFirestore();
  }

  // Load questions dynamically from Firebase Storage
  Future<void> _loadQuestionsFromFirestore() async {
    setState(() {
      isLoadingQuestions = true;
      loadingError = null;
    });

    try {
      print('\n🎯 Loading questions from Firebase Storage for test: ${widget.test.testName}');
      
      // Load questions from Firebase Storage
      final loadedQuestions = await _storageService.loadTestQuestions(
        subject: widget.test.subject,
        chapterIds: widget.test.chapters,
        questionTypes: widget.test.questionTypes,
      );

      if (loadedQuestions.isEmpty) {
        throw Exception('No questions were loaded. Please check if question banks exist in Storage.');
      }

      setState(() {
        questions = loadedQuestions;
        isLoadingQuestions = false;
        timeRemaining = widget.test.duration * 60; // Convert to seconds
      });

      // Start timer after questions are loaded
      _startTimer();
      
      print('✅ Successfully loaded ${questions.length} questions');
    } catch (e) {
      print('❌ Error loading questions: $e');
      setState(() {
        isLoadingQuestions = false;
        loadingError = e.toString();
      });
    }
  }

  void _startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      
      setState(() {
        if (timeRemaining > 0) {
          timeRemaining--;
        } else {
          timer.cancel();
          _handleSubmit();
        }
      });
    });
  }

  String formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  // UPDATED: Now async and includes LLM evaluation
  Future<void> _handleSubmit() async {
    if (!mounted) return;
    timer?.cancel();

    setState(() {
      isEvaluating = true;
      showSubmitConfirm = false;
    });

    try {
      int correctCount = 0;
      int totalScore = 0;
      
      // Separate questions by type
      final mcqQuestions = questions.where((q) => q.type == 'mcq').toList();
      final fibQuestions = questions.where((q) => q.type == 'fillInBlanks').toList();
      final owQuestions = questions.where((q) => q.type == 'oneWord').toList();
      final saQuestions = questions.where((q) => q.type == 'shortAnswer').toList();

      print('\n📊 Evaluating test answers...');
      print('MCQ: ${mcqQuestions.length}, FIB: ${fibQuestions.length}, OW: ${owQuestions.length}, SA: ${saQuestions.length}');

      // 1. Evaluate MCQ questions (instant)
      for (var question in mcqQuestions) {
        final userAnswer = answers[question.id];
        if (userAnswer != null && userAnswer.trim().isNotEmpty) {
          if (userAnswer.trim().toLowerCase() == question.correctAnswer.trim().toLowerCase()) {
            correctCount++;
            totalScore += 100;
            questionScores[question.id] = 100;
          } else {
            questionScores[question.id] = 0;
          }
        } else {
          questionScores[question.id] = 0;
        }
      }

      // 2. Evaluate Fill in Blanks (instant)
      for (var question in fibQuestions) {
        final userAnswer = answers[question.id];
        if (userAnswer != null && userAnswer.trim().isNotEmpty) {
          if (userAnswer.trim().toLowerCase() == question.correctAnswer.trim().toLowerCase()) {
            correctCount++;
            totalScore += 100;
            questionScores[question.id] = 100;
          } else {
            questionScores[question.id] = 0;
          }
        } else {
          questionScores[question.id] = 0;
        }
      }

      // 3. Evaluate One Word questions using LLM
      if (owQuestions.isNotEmpty) {
        print('\n🤖 Evaluating ${owQuestions.length} One Word questions with LLM...');
        for (var question in owQuestions) {
          final userAnswer = answers[question.id] ?? '';
          if (userAnswer.trim().isNotEmpty) {
            try {
              final evaluation = await _evaluateWithLLM(
                question: question.question,
                userAnswer: userAnswer,
                questionType: 'one_word',
                chapterTitle: question.chapterTitle,
              );
              
              final score = (evaluation['score'] as num).toInt();
              questionScores[question.id] = score;
              totalScore += score;
              
              // Store full evaluation data for review screen
              questionEvaluations[question.id] = {
                'score': score,
                'correct_concepts': evaluation['correct_concepts'],
                'missing_concepts': evaluation['missing_concepts'],
                'feedback': evaluation['feedback'],
                'suggested_answer': evaluation['suggested_answer'],
              };
              
              if (score >= 60) {
                correctCount++;
              }
              
              print('✅ OW Question ${question.id}: Score = $score');
            } catch (e) {
              print('⚠️  Error evaluating OW question ${question.id}: $e');
              questionScores[question.id] = 0;
            }
          } else {
            questionScores[question.id] = 0;
          }
        }
      }

      // 4. Evaluate Short Answer questions using LLM
      if (saQuestions.isNotEmpty) {
        print('\n🤖 Evaluating ${saQuestions.length} Short Answer questions with LLM...');
        for (var question in saQuestions) {
          final userAnswer = answers[question.id] ?? '';
          if (userAnswer.trim().isNotEmpty) {
            try {
              final evaluation = await _evaluateWithLLM(
                question: question.question,
                userAnswer: userAnswer,
                questionType: 'short_answer',
                chapterTitle: question.chapterTitle,
              );
              
              final score = (evaluation['score'] as num).toInt();
              questionScores[question.id] = score;
              totalScore += score;
              
              // Store full evaluation data for review screen
              questionEvaluations[question.id] = {
                'score': score,
                'correct_concepts': evaluation['correct_concepts'],
                'missing_concepts': evaluation['missing_concepts'],
                'feedback': evaluation['feedback'],
                'suggested_answer': evaluation['suggested_answer'],
              };
              
              if (score >= 60) {
                correctCount++;
              }
              
              print('✅ SA Question ${question.id}: Score = $score');
            } catch (e) {
              print('⚠️  Error evaluating SA question ${question.id}: $e');
              questionScores[question.id] = 0;
            }
          } else {
            questionScores[question.id] = 0;
          }
        }
      }

      // Calculate overall score (average of all question scores)
      final overallScore = questions.isEmpty ? 0 : (totalScore / questions.length).round();
      final timeSpent = (widget.test.duration * 60) - timeRemaining;

      print('\n✨ Evaluation complete!');
      print('Correct count: $correctCount/${questions.length}');
      print('Overall score: $overallScore%');

      final updatedTest = widget.test.copyWith(
        status: TestStatus.completed,
        score: overallScore,
        userAnswers: answers,
        questions: questions,
        questionScores: questionScores,
        questionEvaluations: questionEvaluations,
      );
      TestManager().updateTest(updatedTest);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TestResultsFinalScreen(
              test: updatedTest,
              timeSpent: timeSpent,
              correctAnswers: correctCount,
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ Error during submission: $e');
      if (mounted) {
        setState(() {
          isEvaluating = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error evaluating test: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  // NEW: Evaluate question using dedicated test evaluation LLM
  Future<Map<String, dynamic>> _evaluateWithLLM({
    required String question,
    required String userAnswer,
    required String questionType,
    required String chapterTitle,
  }) async {
    try {
      print('🔄 Calling Test Evaluation API...');
      print('Question: ${question.substring(0, min(50, question.length))}...');
      print('User Answer: ${userAnswer.substring(0, min(50, userAnswer.length))}...');
      
      // Call the NEW test evaluation API
      final response = await TestAnswerEvaluationService.evaluateAnswer(
        question: question,
        userAnswer: userAnswer,
        questionType: questionType,
        chapterName: chapterTitle,
        subject: widget.test.subject,
        grade: 'Grade 7',
      );
      
      // Extract score and feedback
      final score = response.score;
      
      print('✅ Evaluation complete: Score = $score');
      print('   Correct concepts: ${response.correctConcepts}');
      print('   Missing concepts: ${response.missingConcepts}');
      print('   Feedback: ${response.feedback}');
      
      return {
        'score': score,
        'feedback': response.feedback,
        'correct_concepts': response.correctConcepts,
        'missing_concepts': response.missingConcepts,
        'suggested_answer': response.suggestedAnswer,
      };
    } catch (e) {
      print('❌ Test evaluation error: $e');
      // Fallback: Give partial credit based on answer length
      final wordCount = userAnswer.trim().split(RegExp(r'\s+')).length;
      final fallbackScore = questionType == 'one_word' 
          ? (wordCount >= 1 && wordCount <= 3 ? 50 : 0)
          : (wordCount >= 10 ? 50 : min(wordCount * 5, 100));
      
      return {
        'score': fallbackScore.clamp(0, 100),
        'feedback': 'Unable to evaluate with LLM. Partial credit given based on answer length.',
        'correct_concepts': 'Unable to determine',
        'missing_concepts': 'Unable to determine',
        'suggested_answer': '',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (isLoadingQuestions) {
      return _buildLoadingState();
    }

    // Error state
    if (loadingError != null) {
      return _buildErrorState();
    }

    // NEW: Evaluating state (after submit)
    if (isEvaluating) {
      return _buildEvaluatingState();
    }

    // Empty questions state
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
        ),
        body: const Center(child: Text('No questions available')),
      );
    }

    // Main test screen
    return _buildTestInterface();
  }

  Widget _buildLoadingState() {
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
          'Loading Test',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Color(0xFF3E68FF),
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            const Text(
              'Loading Questions from Firebase Storage...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF222222),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Subject: ${widget.test.subject}',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
            Text(
              'Chapters: ${widget.test.chapters.join(", ")}',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 16),
            const SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: Color(0xFFE5E7EB),
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3E68FF)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // NEW: Evaluating state widget
  Widget _buildEvaluatingState() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: Color(0xFF00C2A8),
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            const Text(
              'Evaluating Your Answers...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Using AI to evaluate subjective questions',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This may take a few moments...',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFF3E68FF), size: 20),
                  SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'AI is analyzing your short answers and one-word responses',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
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
          'Error Loading Test',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE8E8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Color(0xFFFF6B6B),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Failed to Load Questions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                loadingError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF666666),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loadQuestionsFromFirestore,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Loading'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3E68FF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF3E68FF)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTestInterface() {
    final question = questions[currentQuestionIndex];
    final colors = widget.test.getSubjectColors();
    final answeredCount = answers.length;
    final progress = answeredCount / questions.length;

    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Exit Test?'),
            content: const Text('Your progress will be lost. Are you sure?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  timer?.cancel();
                  Navigator.pop(context, true);
                  Navigator.pop(context);
                },
                child: const Text('Exit'),
              ),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () async {
              final shouldExit = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: const Text('Exit Test?'),
                  content: const Text('Your progress will be lost. Are you sure?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        timer?.cancel();
                        Navigator.pop(context, true);
                        Navigator.pop(context);
                      },
                      child: const Text('Exit'),
                    ),
                  ],
                ),
              );
            },
          ),
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.test.testName,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Q${currentQuestionIndex + 1}/${questions.length}',
                      style: const TextStyle(
                        color: Color(0xFF666666),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: timeRemaining < 300 
                      ? const Color(0xFFFFE8E8)
                      : const Color(0xFFF2F6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: timeRemaining < 300
                          ? const Color(0xFFFF6B6B)
                          : const Color(0xFF3E68FF),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatTime(timeRemaining),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: timeRemaining < 300
                            ? const Color(0xFFFF6B6B)
                            : const Color(0xFF3E68FF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                // Progress Bar
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progress: $answeredCount/${questions.length}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF666666),
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()}% Complete',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3E68FF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: const Color(0xFFE5E7EB),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors['color'] as Color? ?? const Color(0xFF3E68FF),
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),

                // Question Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question Type & Chapter Badge
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: question.getTypeColor().withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                question.getTypeLabel(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: question.getTypeColor(),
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
                                'Ch. ${question.chapter}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF3E68FF),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Question Text
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            question.question,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF222222),
                              height: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Answer Section
                        _buildAnswerSection(question),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Navigation Buttons
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                    ),
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        if (currentQuestionIndex > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  currentQuestionIndex--;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF3E68FF)),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Previous',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF3E68FF),
                                ),
                              ),
                            ),
                          ),
                        if (currentQuestionIndex > 0) const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () {
                              if (currentQuestionIndex < questions.length - 1) {
                                setState(() {
                                  currentQuestionIndex++;
                                });
                              } else {
                                setState(() => showSubmitConfirm = true);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: currentQuestionIndex < questions.length - 1
                                  ? const Color(0xFF3E68FF)
                                  : const Color(0xFF00C2A8),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              currentQuestionIndex < questions.length - 1
                                  ? 'Next Question'
                                  : 'Submit Test',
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
            
            // Submit Confirmation Dialog
            if (showSubmitConfirm)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(40),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Submit Test?',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF222222),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'You have answered $answeredCount out of ${questions.length} questions. Are you sure you want to submit?',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15, color: Color(0xFF666666)),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _handleSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00C2A8),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Yes, Submit',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => setState(() => showSubmitConfirm = false),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Color(0xFF3E68FF), width: 2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text(
                              'Continue Test',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF3E68FF)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerSection(TestQuestion question) {
    if (question.type == 'mcq' && question.options != null) {
      return Column(
        children: question.options!.map((option) {
          final isSelected = answers[question.id] == option;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => setState(() => answers[question.id] = option),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFF2F6FF) : const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF3E68FF) : const Color(0xFFE5E7EB),
                    width: 2,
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
                          color: isSelected ? const Color(0xFF3E68FF) : const Color(0xFFD1D5DB),
                          width: 2,
                        ),
                        color: isSelected ? const Color(0xFF3E68FF) : Colors.transparent,
                      ),
                      child: isSelected
                          ? const Icon(Icons.circle, size: 12, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        option,
                        style: TextStyle(
                          fontSize: 15,
                          color: const Color(0xFF222222),
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    } else if (question.type == 'fillInBlanks' || question.type == 'oneWord') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Answer',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF666666)),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => answers[question.id] = value),
            controller: TextEditingController(text: answers[question.id] ?? '')
              ..selection = TextSelection.collapsed(offset: (answers[question.id] ?? '').length),
            decoration: InputDecoration(
              hintText: 'Type your answer here...',
              filled: true,
              fillColor: const Color(0xFFFAFAFA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF3E68FF), width: 2),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      );
    } else if (question.type == 'shortAnswer') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Answer (2-3 sentences)',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF666666)),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => answers[question.id] = value),
            controller: TextEditingController(text: answers[question.id] ?? '')
              ..selection = TextSelection.collapsed(offset: (answers[question.id] ?? '').length),
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Write your answer here...',
              filled: true,
              fillColor: const Color(0xFFFAFAFA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF3E68FF), width: 2),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      );
    }
    return const SizedBox();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
