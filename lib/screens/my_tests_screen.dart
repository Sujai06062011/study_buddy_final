// FILE: lib/screens/my_tests_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/test_manager.dart';
import 'create_test_screen.dart';
import 'test_details_screen.dart';
import 'test_results_screen.dart';

class MyTestsScreen extends StatefulWidget {
  const MyTestsScreen({Key? key}) : super(key: key);

  @override
  State<MyTestsScreen> createState() => _MyTestsScreenState();
}

class _MyTestsScreenState extends State<MyTestsScreen> {
  final _testManager = TestManager();

  void _deleteTest(String testId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Delete Test',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this test? This action cannot be undone.',
            style: TextStyle(
              color: Color(0xFF666666),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF666666),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _testManager.removeTest(testId);
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test deleted'),
                    backgroundColor: Color(0xFFEF4444),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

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
    final tests = _testManager.tests;
    final upcomingTests = _testManager.upcomingTests;
    final completedTests = _testManager.completedTests;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Tests',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${upcomingTests.length} upcoming • ${completedTests.length} completed',
              style: const TextStyle(
                color: Color(0xFF666666),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: tests.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Upcoming Tests Section
                  if (upcomingTests.isNotEmpty) ...[
                    const Text(
                      'Upcoming Tests',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...upcomingTests.map((test) => _buildUpcomingTestCard(test)),
                    const SizedBox(height: 32),
                  ],

                  // Completed Tests Section
                  if (completedTests.isNotEmpty) ...[
                    const Text(
                      'Completed Tests',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...completedTests.map((test) => _buildCompletedTestCard(test)),
                  ],
                ],
              ),
            ),
      floatingActionButton: tests.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateTestScreen(),
                  ),
                ).then((_) => setState(() {}));
              },
              backgroundColor: const Color(0xFF3E68FF),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Create Test',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description,
                size: 60,
                color: Color(0xFF3E68FF),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'No Tests Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Create your first custom test to start\npracticing!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateTestScreen(),
                  ),
                ).then((_) => setState(() {}));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3E68FF),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Create Test',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingTestCard(CustomTest test) {
    final colors = test.getSubjectColors();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors['bgColor'],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (colors['color'] as Color).withOpacity(0.3),
          width: 1,
        ),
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
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C2A8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Ready',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            test.subject,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors['color'],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.description, size: 16, color: Color(0xFF666666)),
              const SizedBox(width: 6),
              Text(
                '${test.chapters.length} chapters • ${test.totalQuestions} questions',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Color(0xFF666666)),
              const SizedBox(width: 6),
              Text(
                '${test.duration} minutes',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Color(0xFF666666)),
              const SizedBox(width: 6),
              Text(
                '${formatDate(test.scheduledDate)} at ${formatTime(test.scheduledTime)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TestDetailsScreen(test: test),
                ),
              ).then((_) => setState(() {}));
            },
            child: Row(
              children: [
                Icon(Icons.play_arrow, size: 20, color: colors['color']),
                const SizedBox(width: 8),
                Text(
                  'Start Test',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors['color'],
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, size: 20, color: colors['color']),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedTestCard(CustomTest test) {
    final score = test.score ?? 0;
    final scoreColor = score >= 75
        ? const Color(0xFF00C2A8)
        : score >= 50
            ? const Color(0xFFFFA500)
            : const Color(0xFFFF6B6B);
    final scoreBgColor = score >= 75
        ? const Color(0xFFE8FCF1)
        : score >= 50
            ? const Color(0xFFFFF4E1)
            : const Color(0xFFFFE8E8);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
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
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: scoreBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$score%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            test.subject,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Color(0xFF666666)),
              const SizedBox(width: 6),
              Text(
                'Completed on ${formatDate(test.scheduledDate)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.description, size: 16, color: Color(0xFF666666)),
              const SizedBox(width: 6),
              Text(
                '${test.totalQuestions} questions',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TestResultsScreen(
                    test: test,
                    timeSpent: test.duration * 60, // Mock time spent
                    correctAnswers: ((test.totalQuestions * score) / 100).round(),
                  ),
                ),
              ).then((_) => setState(() {}));
            },
            child: Row(
              children: [
                const Text(
                  'View Results',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3E68FF),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 20, color: Color(0xFF3E68FF)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
