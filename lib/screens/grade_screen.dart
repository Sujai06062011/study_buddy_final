// FILE: lib/screens/grade_screen.dart
// UPDATED: Removed toggle option and progress tracking banner - always uses new UI

import 'package:flutter/material.dart';
import '../services/curriculum_service.dart';
import '../models/curriculum_models.dart';
import 'subject_home_screen_v2.dart';

class GradeScreen extends StatefulWidget {
  final int gradeNumber;

  const GradeScreen({
    Key? key,
    required this.gradeNumber,
  }) : super(key: key);

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _GradeScreenState extends State<GradeScreen> {
  List<Subject> _subjects = [];
  String _gradeName = '';
  String _gradeDescription = '';
  String _gradeEmoji = '🎓';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGradeData();
  }

  Future<void> _loadGradeData() async {
    final gradeInfo = await CurriculumService.getGradeInfo(widget.gradeNumber);
    final subjects = await CurriculumService.getSubjectsForGrade(widget.gradeNumber);

    setState(() {
      _gradeName = gradeInfo['name'] ?? 'Grade ${widget.gradeNumber}';
      _gradeDescription = gradeInfo['description'] ?? 'CBSE (NCERT Syllabus)';
      _gradeEmoji = gradeInfo['emoji'] ?? '🎓';
      _subjects = subjects;
      _isLoading = false;
    });
  }

  Color _parseColor(String colorString) {
    final hexColor = colorString.replaceAll('#', '');
    return Color(int.parse('FF$hexColor', radix: 16));
  }

  void _navigateToSubject(Subject subject) {
    final color = _parseColor(subject.color);
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectHomeScreenV2(
          gradeNumber: widget.gradeNumber,
          subject: subject.name,
          icon: subject.emoji,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_gradeName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        // REMOVED: Toggle button
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumb
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Dashboard',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4E7FFF),
                          ),
                        ),
                      ),
                      const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                      Text(
                        _gradeName,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1F1F1F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // REMOVED: Progress Tracking Mode banner

                  // Subject selection text
                  const Text(
                    'Choose a subject to start learning',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B7280),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Subjects List
                  ..._subjects.asMap().entries.map((entry) {
                    final subject = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GestureDetector(
                        onTap: () => _navigateToSubject(subject),
                        child: _buildSubjectCard(
                          subject.emoji,
                          subject.name,
                          '${subject.totalChapters} Chapters',
                          _parseColor(subject.color),
                        ),
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 16),

                  // About Grade
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(_gradeEmoji, style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Text(
                              'About $_gradeName',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Comprehensive curriculum designed for deep conceptual understanding with interactive AI support.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                            height: 1.5,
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

  Widget _buildSubjectCard(
    String emoji,
    String title,
    String chapters,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  chapters,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 20,
            color: Color(0xFF6B7280),
          ),
        ],
      ),
    );
  }
}
