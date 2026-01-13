// FILE: lib/screens/study_planner_selection_screen.dart

import 'package:flutter/material.dart';
import 'study_plan_view_screen.dart';

class StudyPlannerSelectionScreen extends StatefulWidget {
  const StudyPlannerSelectionScreen({Key? key}) : super(key: key);

  @override
  State<StudyPlannerSelectionScreen> createState() => _StudyPlannerSelectionScreenState();
}

class _StudyPlannerSelectionScreenState extends State<StudyPlannerSelectionScreen> {
  String? selectedSubject;
  Set<int> selectedChapters = {};
  String? selectedTimeAvailable;
  int? selectedDays;
  String? selectedPreferredTime;

  final Map<String, List<Map<String, dynamic>>> subjectChapters = {
    'Science': [
      {'id': 1, 'title': 'Nutrition in Plants'},
      {'id': 2, 'title': 'Nutrition in Animals'},
      {'id': 3, 'title': 'Fibre to Fabric'},
      {'id': 4, 'title': 'Heat and Temperature'},
      {'id': 5, 'title': 'Acids, Bases and Salts'},
      {'id': 6, 'title': 'Physical and Chemical Changes'},
      {'id': 7, 'title': 'Weather, Climate and Adaptations'},
      {'id': 8, 'title': 'Winds, Storms and Cyclones'},
      {'id': 9, 'title': 'Soil'},
      {'id': 10, 'title': 'Respiration in Organisms'},
      {'id': 11, 'title': 'Transportation in Animals and Plants'},
      {'id': 12, 'title': 'Reproduction in Plants'},
    ],
    'Mathematics': [
      {'id': 1, 'title': 'Integers'},
      {'id': 2, 'title': 'Fractions and Decimals'},
      {'id': 3, 'title': 'Data Handling'},
      {'id': 4, 'title': 'Simple Equations'},
      {'id': 5, 'title': 'Lines and Angles'},
      {'id': 6, 'title': 'The Triangle and its Properties'},
      {'id': 7, 'title': 'Congruence of Triangles'},
      {'id': 8, 'title': 'Comparing Quantities'},
      {'id': 9, 'title': 'Rational Numbers'},
      {'id': 10, 'title': 'Practical Geometry'},
      {'id': 11, 'title': 'Perimeter and Area'},
      {'id': 12, 'title': 'Algebraic Expressions'},
    ],
    'English': [
      {'id': 1, 'title': 'Three Questions'},
      {'id': 2, 'title': 'A Gift of Chappals'},
      {'id': 3, 'title': 'Gopal and the Hilsa Fish'},
      {'id': 4, 'title': 'The Ashes That Made Trees Bloom'},
      {'id': 5, 'title': 'Quality'},
      {'id': 6, 'title': 'Expert Detectives'},
      {'id': 7, 'title': 'The Invention of Vita-Wonk'},
      {'id': 8, 'title': 'Fire Friend and Foe'},
      {'id': 9, 'title': 'A Bicycle in Good Repair'},
      {'id': 10, 'title': 'The Story of Cricket'},
      {'id': 11, 'title': 'Golu Grows a Nose'},
      {'id': 12, 'title': 'The Tiny Teacher'},
    ],
    'Social Studies': [
      {'id': 1, 'title': 'On Equality'},
      {'id': 2, 'title': 'Role of the Government in Health'},
      {'id': 3, 'title': 'How the State Government Works'},
      {'id': 4, 'title': 'Growing up as Boys and Girls'},
      {'id': 5, 'title': 'Women Change the World'},
      {'id': 6, 'title': 'Understanding Media'},
      {'id': 7, 'title': 'Understanding Advertising'},
      {'id': 8, 'title': 'Markets Around Us'},
      {'id': 9, 'title': 'A Shirt in the Market'},
      {'id': 10, 'title': 'Struggles for Equality'},
      {'id': 11, 'title': 'Environment'},
      {'id': 12, 'title': 'Tracing Changes Through a Thousand Years'},
    ],
  };

  final List<String> timeOptions = [
    '1-1.5 hours/day',
    '1.5-2 hours/day',
    '2-3 hours/day',
  ];

  final List<int> daysOptions = [3, 5, 7, 10, 14];

  final List<String> timeSlots = ['Morning', 'Afternoon', 'Evening', 'Night'];

  bool get canGeneratePlan {
    return selectedSubject != null &&
        selectedChapters.isNotEmpty &&
        selectedTimeAvailable != null &&
        selectedDays != null &&
        selectedPreferredTime != null;
  }

  void _generatePlan() {
    if (canGeneratePlan) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StudyPlanViewScreen(
            subject: selectedSubject!,
            chapters: selectedChapters.toList(),
            timeAvailable: selectedTimeAvailable!,
            days: selectedDays!,
            preferredTime: selectedPreferredTime!,
          ),
        ),
      );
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
        title: const Text(
          'Create Study Plan',
          style: TextStyle(
            color: Colors.black,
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
                  _buildSection(
                    '1. Select Subject',
                    _buildSubjectSelection(),
                  ),
                  const SizedBox(height: 24),
                  if (selectedSubject != null) ...[
                    _buildSection(
                      '2. Select Chapters',
                      _buildChapterSelection(),
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (selectedChapters.isNotEmpty) ...[
                    _buildSection(
                      '3. Time Available Per Day',
                      _buildTimeSelection(),
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (selectedTimeAvailable != null) ...[
                    _buildSection(
                      '4. Study Duration',
                      _buildDaysSelection(),
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (selectedDays != null) ...[
                    _buildSection(
                      '5. Preferred Time',
                      _buildPreferredTimeSelection(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF3F4F6)),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canGeneratePlan ? _generatePlan : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canGeneratePlan
                      ? const Color(0xFF4E7FFF)
                      : const Color(0xFFD1D5DB),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Generate Study Plan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F1F1F),
          ),
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }

  Widget _buildSubjectSelection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: subjectChapters.keys.map((subject) {
        final isSelected = selectedSubject == subject;
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedSubject = subject;
              selectedChapters.clear();
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF4E7FFF) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Text(
              subject,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChapterSelection() {
    final chapters = subjectChapters[selectedSubject!]!;
    return Column(
      children: chapters.map((chapter) {
        final isSelected = selectedChapters.contains(chapter['id']);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  selectedChapters.remove(chapter['id']);
                } else {
                  selectedChapters.add(chapter['id'] as int);
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF4E7FFF) : Colors.white,
                      border: Border.all(
                        color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFD1D5DB),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${chapter['id']}. ${chapter['title']}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: const Color(0xFF1F1F1F),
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
  }

  Widget _buildTimeSelection() {
    return Column(
      children: timeOptions.map((time) {
        final isSelected = selectedTimeAvailable == time;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedTimeAvailable = time;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFF6B7280),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: const Color(0xFF1F1F1F),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDaysSelection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: daysOptions.map((days) {
        final isSelected = selectedDays == days;
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedDays = days;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF4E7FFF) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
                width: 2,
              ),
            ),
            child: Text(
              '$days days',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPreferredTimeSelection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: timeSlots.map((timeSlot) {
        final isSelected = selectedPreferredTime == timeSlot;
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedPreferredTime = timeSlot;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF4E7FFF) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
                width: 2,
              ),
            ),
            child: Text(
              timeSlot,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
