// FILE: lib/screens/create_test_success_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/test_manager.dart';
import 'dashboard_screen.dart';

class CreateTestSuccessScreen extends StatelessWidget {
  final String testName;
  final String subject;
  final List<String> chapters;
  final int totalQuestions;
  final int duration;
  final DateTime scheduledDate;
  final TimeOfDay scheduledTime;
  final Map<String, bool> questionTypes;
  final Map<String, int> questionCounts;

  const CreateTestSuccessScreen({
    Key? key,
    required this.testName,
    required this.subject,
    required this.chapters,
    required this.totalQuestions,
    required this.duration,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.questionTypes,
    required this.questionCounts,
  }) : super(key: key);

  String formatDate(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }

  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  List<ChapterInfo> getChapterTitles() {
    // Get chapter titles based on chapters and subject
    final Map<String, Map<String, String>> chapterData = {
      'Science': {
        '1': 'Nutrition in Plants',
        '2': 'Nutrition in Animals',
        '3': 'Fibre to Fabric',
        '4': 'Heat and Temperature',
        '5': 'Acids, Bases and Salts',
        '6': 'Physical and Chemical Changes',
        '7': 'Weather, Climate and Adaptations',
        '8': 'Winds, Storms and Cyclones',
        '9': 'Soil',
        '10': 'Respiration in Organisms',
        '11': 'Transportation in Animals and Plants',
        '12': 'Reproduction in Plants',
      },
      'Mathematics': {
        '1': 'Integers',
        '2': 'Fractions and Decimals',
        '3': 'Data Handling',
        '4': 'Simple Equations',
        '5': 'Lines and Angles',
        '6': 'The Triangle and its Properties',
        '7': 'Congruence of Triangles',
        '8': 'Comparing Quantities',
        '9': 'Rational Numbers',
        '10': 'Practical Geometry',
        '11': 'Perimeter and Area',
        '12': 'Algebraic Expressions',
      },
      'English': {
        '1': 'Three Questions',
        '2': 'A Gift of Chappals',
        '3': 'Gopal and the Hilsa-fish',
        '4': 'The Ashes That Made Trees Bloom',
        '5': 'Quality',
        '6': 'Expert Detectives',
        '7': 'The Invention of Vita-Wonk',
        '8': 'Fire: Friend and Foe',
        '9': 'A Bicycle in Good Repair',
        '10': 'The Story of Cricket',
        '11': 'Meadow Surprises',
        '12': 'Garden Snake',
      },
      'Social Studies': {
        '1': 'Tracing Changes Through a Thousand Years',
        '2': 'New Kings and Kingdoms',
        '3': 'The Delhi Sultans',
        '4': 'The Mughal Empire',
        '5': 'Rulers and Buildings',
        '6': 'Towns, Traders and Craftspersons',
        '7': 'Tribes, Nomads and Settled Communities',
        '8': 'Devotional Paths to the Divine',
        '9': 'The Making of Regional Cultures',
        '10': 'Eighteenth-Century Political Formations',
        '11': 'Our Environment',
        '12': 'Human Environment - Settlement, Transport',
      },
    };

    return chapters.map((id) {
      return ChapterInfo(
        id: id,
        title: chapterData[subject]?[id] ?? 'Chapter $id',
        lessons: 5,
      );
    }).toList();
  }

  void saveTest(BuildContext context) {
    final test = CustomTest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      testName: testName,
      subject: subject,
      chapters: chapters,
      chapterTitles: getChapterTitles(),
      totalQuestions: totalQuestions,
      duration: duration,
      scheduledDate: scheduledDate,
      scheduledTime: '${scheduledTime.hour}:${scheduledTime.minute}',
      status: TestStatus.upcoming,
      questionTypes: QuestionTypes(
        mcqEnabled: questionTypes['mcq']!,
        mcqCount: questionCounts['mcq']!,
        fillInBlanksEnabled: questionTypes['fillInBlanks']!,
        fillInBlanksCount: questionCounts['fillInBlanks']!,
        oneWordEnabled: questionTypes['oneWord']!,
        oneWordCount: questionCounts['oneWord']!,
        shortAnswerEnabled: questionTypes['shortAnswer']!,
        shortAnswerCount: questionCounts['shortAnswer']!,
      ),
    );

    TestManager().addTest(test);
  }

  @override
  Widget build(BuildContext context) {
    // Save the test when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      saveTest(context);
    });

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
                    const SizedBox(height: 40),

                    // Success Icon
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8FCEF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        size: 56,
                        color: Color(0xFF00C2A8),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Test Created Successfully!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Your custom test has been scheduled',
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF666666),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 32),

                    // Test Details Card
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
                          Text(
                            testName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subject,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 24),

                          _buildInfoRow(Icons.description, 'Chapters', '${chapters.length} selected'),
                          const SizedBox(height: 16),
                          _buildInfoRow(Icons.quiz, 'Total Questions', '$totalQuestions questions'),
                          const SizedBox(height: 16),
                          _buildInfoRow(Icons.access_time, 'Duration', '$duration minutes'),
                          const SizedBox(height: 16),
                          _buildInfoRow(
                            Icons.calendar_today,
                            'Scheduled For',
                            '${formatDate(scheduledDate)} at ${formatTime(scheduledTime)}',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Question Breakdown
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Question Breakdown',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF222222),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (questionTypes['mcq']!)
                            _buildQuestionTypeRow('Multiple Choice', questionCounts['mcq']!, const Color(0xFF3E68FF)),
                          if (questionTypes['fillInBlanks']!)
                            _buildQuestionTypeRow('Fill in the Blanks', questionCounts['fillInBlanks']!, const Color(0xFF00C2A8)),
                          if (questionTypes['oneWord']!)
                            _buildQuestionTypeRow('One Word / 1 Mark', questionCounts['oneWord']!, const Color(0xFFFFA500)),
                          if (questionTypes['shortAnswer']!)
                            _buildQuestionTypeRow('Short Answer', questionCounts['shortAnswer']!, const Color(0xFFFF6B6B)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Reminder
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1CC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Text('💡', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Reminder: You\'ll receive a notification 15 minutes before the scheduled test time.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF222222),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Back to Dashboard Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    // Pop all screens and go back to dashboard
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => DashboardScreen()),
                      (route) => false,
                    );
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
            ),
          ],
        ),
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
