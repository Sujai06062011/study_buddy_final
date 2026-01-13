// FILE: lib/screens/chapter_detail_screen.dart

import 'package:flutter/material.dart';
import 'chapter_section_screen.dart';
import 'quiz_screen.dart';
import 'plus_points_screen.dart';
import 'interactive_diagram_screen.dart';

class ChapterDetailScreen extends StatelessWidget {
  final String chapterNumber;
  final String chapterTitle;
  final String subject; // Add this

  const ChapterDetailScreen({
    Key? key,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.subject,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Chapter $chapterNumber',
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chapter Header
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapterTitle,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Review Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Review basics before diving in',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF92400E),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Section Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildSectionCard(
                    context,
                    icon: Icons.description_outlined,
                    iconColor: const Color(0xFF4E7FFF),
                    backgroundColor: const Color(0xFFEFF6FF),
                    title: 'Must-Know Concepts',
                    subtitle: 'Core concepts for this chapter',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChapterSectionScreen(
                            chapterTitle: chapterTitle,
                            sectionType: 'Must-Know Concepts',
                            subtitle: 'Core concepts for this chapter',
                            subject: subject,
                            chapterNumber: int.parse(chapterNumber),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    context,
                    icon: Icons.description_outlined,
                    iconColor: const Color(0xFF10B981),
                    backgroundColor: const Color(0xFFECFDF5),
                    title: 'Good-to-Know Concepts',
                    subtitle: 'Additional insights and details',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChapterSectionScreen(
                            chapterTitle: chapterTitle,
                            sectionType: 'Good-to-Know Concepts',
                            subtitle: 'Additional insights and details',
                            subject: subject,
                            chapterNumber: int.parse(chapterNumber),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    context,
                    icon: Icons.description_outlined,
                    iconColor: const Color(0xFF6B7280),
                    backgroundColor: const Color(0xFFF3F4F6),
                    title: 'Industry Insights',
                    subtitle: 'Beyond the Classroom: See Concepts in Action',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChapterSectionScreen(
                            chapterTitle: chapterTitle,
                            sectionType: 'Industry Insights',
                            subtitle: 'Beyond the Classroom: See Concepts in Action',
                            subject: subject,
                            chapterNumber: int.parse(chapterNumber),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    context,
                    icon: Icons.quiz_outlined,
                    iconColor: const Color(0xFF06B6D4),
                    backgroundColor: const Color(0xFFCFFAFE),
                    title: 'Take Quiz',
                    subtitle: 'Test Your Knowledge',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizScreen(
                            chapterTitle: chapterTitle,
                            subject: subject,
                            chapterNumber: int.parse(chapterNumber),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    context,
                    icon: Icons.stars_outlined,
                    iconColor: const Color(0xFFEC4899),
                    backgroundColor: const Color(0xFFFCE7F3),
                    title: 'Plus Points',
                    subtitle: 'Get My Score',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PlusPointsScreen(
                          subject: subject,
                          chapterNumber: int.parse(chapterNumber),  // ✅ Convert String to int
                          chapterTitle: chapterTitle,                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    context,
                    icon: Icons.account_tree_outlined,
                    iconColor: const Color(0xFF8B5CF6),
                    backgroundColor: const Color(0xFFF3E8FF),
                    title: 'Interactive Diagram',
                    subtitle: 'Visualize Concepts',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => InteractiveDiagramScreen(
                            chapterTitle: chapterTitle,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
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
}
