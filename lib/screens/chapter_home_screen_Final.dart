// FILE: lib/screens/chapter_home_screen.dart
// UPDATED: Fixed breadcrumb navigation

import 'package:flutter/material.dart';
import 'photosynthesis_learning_advanced.dart';
import 'reading_view_screen.dart';
import 'ai_learning_screen.dart';
import 'simple_overview_screen.dart';
import 'chapter_section_screen.dart';
import 'quiz_screen.dart';
import 'plus_points_screen.dart';

class ChapterHomeScreen extends StatelessWidget {
  final String subject;
  final int chapterNumber;
  final String chapterTitle;
  final Color color;
  

  const ChapterHomeScreen({
    Key? key,
    required this.subject,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Ch $chapterNumber'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb - FIXED
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    // Navigate back to dashboard (pop 3 times: chapter -> subject -> grade)
                    Navigator.of(context).pop(); // Pop chapter
                    Navigator.of(context).pop(); // Pop subject
                    Navigator.of(context).pop(); // Pop grade
                  },
                  child: const Text('Dashboard', style: TextStyle(fontSize: 14, color: Color(0xFF4E7FFF))),
                ),
                const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                GestureDetector(
                  onTap: () {
                    // Navigate back to grade screen (pop 2 times: chapter -> subject)
                    Navigator.of(context).pop(); // Pop chapter
                    Navigator.of(context).pop(); // Pop subject
                  },
                  child: const Text('Grade 7', style: TextStyle(fontSize: 14, color: Color(0xFF4E7FFF))),
                ),
                const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                GestureDetector(
                  onTap: () {
                    // Navigate back to subject screen (pop 1 time)
                    Navigator.of(context).pop();
                  },
                  child: Text(subject, style: const TextStyle(fontSize: 14, color: Color(0xFF4E7FFF))),
                ),
                const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                Text('Ch $chapterNumber', style: const TextStyle(fontSize: 14, color: Color(0xFF1F1F1F), fontWeight: FontWeight.w600)),
              ],
            ),

            const SizedBox(height: 16),

            // Chapter Title
            const Text(
              'Chapter',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 4),
            Text(
              chapterTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),

            const SizedBox(height: 24),

            // Learning Modes
            const Text(
              'Choose Learning Mode',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReadingViewScreen(
                            subject: subject,
                            chapterNumber: chapterNumber,
                            chapterTitle: chapterTitle,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.menu_book, size: 32, color: Color(0xFF4E7FFF)),
                          SizedBox(height: 8),
                          Text(
                            'Read Mode',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AILearningScreen(
                            subject: subject,              
                            chapterNumber: chapterNumber,
                            chapterTitle: chapterTitle
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.mic, size: 32, color: Color(0xFF10B981)),
                          SizedBox(height: 8),
                          Text(
                            'Ask Li',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Chapter Sections
            const Text(
              'Chapter Sections',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            _buildSectionCard(
              context,
              '✨',
              'Simple Overview',
              'Quick understanding of the chapter',
              const Color(0xFFE9D5FF),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SimpleOverviewScreen(
                      chapterTitle: chapterTitle,
                      subject: subject,
                      chapterNumber: chapterNumber,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _buildSectionCard(
              context,
              '📚',
              'Pre-Requisites',
              'Review basics before diving in',
              const Color(0xFFFEF3C7),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChapterSectionScreen(
                      chapterTitle: chapterTitle,
                      sectionType: 'Pre-Requisites',
                      subtitle: 'Review basics before diving in',
                      subject: subject,
                      chapterNumber: chapterNumber,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _buildSectionCard(
              context,
              '📄',
              'Must-Know Concepts',
              'Core concepts for this chapter',
              const Color(0xFFDBEAFE),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChapterSectionScreen(
                      chapterTitle: chapterTitle,
                      sectionType: 'Must-Know Concepts',
                      subtitle: 'Core concepts for this chapter',
                      subject: subject,
                      chapterNumber: chapterNumber,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _buildSectionCard(
              context,
              '📄',
              'Good-to-Know Concepts',
              'Additional insights and details',
              const Color(0xFFD1FAE5),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChapterSectionScreen(
                      chapterTitle: chapterTitle,
                      sectionType: 'Good-to-Know Concepts',
                      subtitle: 'Additional insights and details',
                      subject: subject,
                      chapterNumber: chapterNumber,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _buildSectionCard(
              context,
              '📄',
              'Industry Insights',
              'Beyond the Classroom: See Concepts in Action',
              const Color(0xFFF3F4F6),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChapterSectionScreen(
                      chapterTitle: chapterTitle,
                      sectionType: 'Industry Insights',
                      subtitle: 'Beyond the classroom—real-world connection',
                      subject: subject,
                      chapterNumber: chapterNumber,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // NEW: Take Quiz Section
            _buildSectionCard(
              context,
              '📝',
              'Take Quiz',
              'Test Your Knowledge',
              const Color(0xFFCFFAFE),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(
                      chapterTitle: chapterTitle,
                      subject: subject,
                      chapterNumber: chapterNumber,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // NEW: Plus Points Section
            _buildSectionCard(
              context,
              '⭐',
              'Plus Points',
              'Get My Score',
              const Color(0xFFFCE7F3),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlusPointsScreen(
                        subject: subject,
                        chapterNumber: chapterNumber,  
                        chapterTitle: chapterTitle,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // NEW: Interactive Diagram Section
            _buildSectionCard(
              context,
              '🔬',
              'Interactive Diagram',
              'Visualize Concepts',
              const Color(0xFFF3E8FF),
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PhotosynthesisLearningAdvanced(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    String emoji,
    String title,
    String subtitle,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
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
