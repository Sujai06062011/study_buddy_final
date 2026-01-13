// FILE: lib/screens/create_test_settings_screen.dart

import 'package:flutter/material.dart';
import 'create_test_success_screen.dart';

class CreateTestSettingsScreen extends StatefulWidget {
  final String subject;
  final List<String> chapters;

  const CreateTestSettingsScreen({
    Key? key,
    required this.subject,
    required this.chapters,
  }) : super(key: key);

  @override
  State<CreateTestSettingsScreen> createState() => _CreateTestSettingsScreenState();
}

class _CreateTestSettingsScreenState extends State<CreateTestSettingsScreen> {
  final TextEditingController testNameController = TextEditingController();
  
  // Question Types Selection
  Map<String, bool> questionTypesEnabled = {
    'mcq': true,
    'fillInBlanks': false,
    'oneWord': false,
    'shortAnswer': false,
  };

  Map<String, int> questionCounts = {
    'mcq': 10,
    'fillInBlanks': 5,
    'oneWord': 5,
    'shortAnswer': 3,
  };

  int duration = 30;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  int getTotalQuestions() {
    int total = 0;
    if (questionTypesEnabled['mcq']!) total += questionCounts['mcq']!;
    if (questionTypesEnabled['fillInBlanks']!) total += questionCounts['fillInBlanks']!;
    if (questionTypesEnabled['oneWord']!) total += questionCounts['oneWord']!;
    if (questionTypesEnabled['shortAnswer']!) total += questionCounts['shortAnswer']!;
    return total;
  }

  bool get isValid {
    return testNameController.text.trim().isNotEmpty &&
        questionTypesEnabled.values.any((v) => v) &&
        duration > 0 &&
        selectedDate != null &&
        selectedTime != null;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF3E68FF),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF3E68FF),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
              'Test Settings',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Step 3 of 3: Configure your test',
              style: TextStyle(
                color: Color(0xFF666666),
                fontSize: 12,
              ),
            ),
          ],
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
                  // Summary Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F6FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.subject,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF222222),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${widget.chapters.length} chapter${widget.chapters.length != 1 ? 's' : ''} selected',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Test Name
                  const Text(
                    'Test Name',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: testNameController,
                    decoration: InputDecoration(
                      hintText: 'e.g., Unit Test 1, Midterm Exam, Chapter Review',
                      hintStyle: const TextStyle(color: Color(0xFF999999)),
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
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Give your test a meaningful name',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999999),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Question Types
                  const Text(
                    'Question Types',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildQuestionType(
                    'mcq',
                    'Multiple Choice Questions',
                    '4 options with 1 correct answer',
                    const Color(0xFF3E68FF),
                    const Color(0xFFF2F6FF),
                    Icons.check_circle_outline,
                  ),
                  const SizedBox(height: 12),

                  _buildQuestionType(
                    'fillInBlanks',
                    'Fill in the Blanks',
                    'Complete the missing words',
                    const Color(0xFF00C2A8),
                    const Color(0xFFE8FCEF),
                    Icons.edit_outlined,
                  ),
                  const SizedBox(height: 12),

                  _buildQuestionType(
                    'oneWord',
                    'One Word / 1 Mark',
                    'Brief single-word answers',
                    const Color(0xFFFFA500),
                    const Color(0xFFFFF4E1),
                    Icons.short_text,
                  ),
                  const SizedBox(height: 12),

                  _buildQuestionType(
                    'shortAnswer',
                    'Short Answer Questions',
                    '2-3 sentence descriptive answers',
                    const Color(0xFFFF6B6B),
                    const Color(0xFFFFE8E8),
                    Icons.notes,
                  ),

                  const SizedBox(height: 24),

                  // Total Questions
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F6FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.assignment, color: Color(0xFF3E68FF), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Total Questions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF222222),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${getTotalQuestions()}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3E68FF),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Test Duration
                  const Text(
                    'Test Duration',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.access_time, color: Color(0xFF3E68FF), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Time Limit (minutes)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF222222),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (duration > 15) {
                                  setState(() {
                                    duration -= 5;
                                  });
                                }
                              },
                              icon: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5E7EB),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Text(
                                    '−',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF222222),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE5E7EB)),
                                ),
                                child: Text(
                                  '$duration',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF222222),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  duration += 5;
                                });
                              },
                              icon: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3E68FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Text(
                                    '+',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Schedule Test
                  const Text(
                    'Schedule Test',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Test Date
                  InkWell(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Color(0xFF3E68FF), size: 20),
                          const SizedBox(width: 12),
                          Text(
                            selectedDate == null
                                ? 'Test Date'
                                : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                            style: TextStyle(
                              fontSize: 15,
                              color: selectedDate == null ? const Color(0xFF999999) : const Color(0xFF222222),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Start Time
                  InkWell(
                    onTap: _selectTime,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, color: Color(0xFF3E68FF), size: 20),
                          const SizedBox(width: 12),
                          Text(
                            selectedTime == null
                                ? 'Start Time'
                                : selectedTime!.format(context),
                            style: TextStyle(
                              fontSize: 15,
                              color: selectedTime == null ? const Color(0xFF999999) : const Color(0xFF222222),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Create Test Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF0F0F0), width: 1),
              ),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: !isValid
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateTestSuccessScreen(
                                testName: testNameController.text.trim(),
                                subject: widget.subject,
                                chapters: widget.chapters,
                                totalQuestions: getTotalQuestions(),
                                duration: duration,
                                scheduledDate: selectedDate!,
                                scheduledTime: selectedTime!,
                                questionTypes: questionTypesEnabled,
                                questionCounts: questionCounts,
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C2A8),
                    disabledBackgroundColor: const Color(0xFFE5E7EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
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
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionType(
    String key,
    String title,
    String subtitle,
    Color color,
    Color bgColor,
    IconData icon,
  ) {
    final isEnabled = questionTypesEnabled[key]!;
    final count = questionCounts[key]!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isEnabled ? bgColor : const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEnabled ? color : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    questionTypesEnabled[key] = !isEnabled;
                  });
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isEnabled ? color : const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: isEnabled
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isEnabled) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const SizedBox(width: 36),
                const Text(
                  'Questions:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF666666),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      if (count > 1) {
                        setState(() {
                          questionCounts[key] = count - 1;
                        });
                      }
                    },
                    icon: const Icon(Icons.remove, size: 16),
                  ),
                ),
                Container(
                  width: 60,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      setState(() {
                        questionCounts[key] = count + 1;
                      });
                    },
                    icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    testNameController.dispose();
    super.dispose();
  }
}
