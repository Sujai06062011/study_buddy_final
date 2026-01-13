// FILE: lib/screens/chapter_home_screen.dart
// UPDATED: Added "Learn with Li" video lesson feature + Audio mode option

import 'package:flutter/material.dart';
import 'photosynthesis_learning_advanced.dart';
import 'reading_view_screen.dart';
import 'ai_learning_screen.dart';
import 'simple_overview_screen.dart';
import 'chapter_section_screen.dart';
import 'quiz_screen.dart';
import 'plus_points_screen.dart';
import 'li_teacher_video_screen.dart';  // NEW
import '../services/tavus_api_service.dart';  // NEW
import '../services/elevenlabs_audio_service.dart';
import 'elevenlabs_learning_screen.dart';
import '../services/elevenlabs_audio_service.dart';
// import '../services/auth_service.dart';  // Optional - uncomment if you have this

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

  // 🎯 NEW: Configuration - Choose default mode and enable/disable toggle
  static const bool USE_VIDEO_BY_DEFAULT = true;     // true = Video, false = Audio
  static const bool ALLOW_USER_TO_CHOOSE = true;     // true = Show dialog, false = Use default

  /// NEW: Main entry point - decides between showing dialog or using default
  Future<void> _launchLiTeacher(BuildContext context) async {
    if (ALLOW_USER_TO_CHOOSE) {
      // Show dialog to let user choose
      final mode = await _showModeSelectionDialog(context);
      if (mode == null) return; // User cancelled
      
      if (mode == 'video') {
        await _launchVideoMode(context);
      } else {
        await _launchAudioMode(context);
      }
    } else {
      // Use configured default
      if (USE_VIDEO_BY_DEFAULT) {
        await _launchVideoMode(context);
      } else {
        await _launchAudioMode(context);
      }
    }
  }

  /// NEW: Show dialog to choose between video and audio
  Future<String?> _showModeSelectionDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Learning Mode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'How would you like to learn with Gloria?',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            
            // Video Option
            InkWell(
              onTap: () => Navigator.pop(context, 'video'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF8B5CF6), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.videocam, color: Color(0xFF8B5CF6), size: 32),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Video Chat',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'See Gloria on video',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Audio Option
            InkWell(
              onTap: () => Navigator.pop(context, 'audio'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF10B981), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mic, color: Color(0xFF10B981), size: 32),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Voice Chat',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Audio only (saves data)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// EXISTING: Video mode with Tavus (unchanged)
  Future<void> _launchVideoMode(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Preparing your lesson with Gloria...',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'This may take a few seconds',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Get student name - use your auth service if available
      // If you don't have AuthService yet, just use a default name
      String studentName = 'Student';
      int grade = 7;
      
      // If you have AuthService, uncomment these lines:
      // studentName = AuthService.getCurrentUserName() ?? 'Student';
      // grade = AuthService.getCurrentUserGrade() ?? 7;

      // Create Tavus lesson via API
      final response = await TavusApiService.createLesson(
        subject: subject,
        chapterNumber: chapterNumber,
        chapterTitle: chapterTitle,
        studentName: studentName,
        grade: grade,
      );

      // Close loading dialog
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Navigate to video screen
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LiTeacherVideoScreen(
              conversationUrl: response.conversationUrl,
              conversationId: response.conversationId,
              chapterTitle: chapterTitle,
              subject: subject,
              chapterNumber: chapterNumber,
              studentName: studentName,  // Pass student name to video screen
            ),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Show error dialog
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Connection Error'),
            content: Text(
              'Unable to start lesson with Li. Please check your internet connection and try again.\n\nError: $e',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  /// NEW: Audio mode with OpenAI
  Future<void> _launchAudioMode(BuildContext context) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const Center(
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Connecting to Gloria...'),
            ],
          ),
        ),
      ),
    ),
  );

  try {
    String studentName = 'Student';
    int grade = 7;

    final response = await ElevenLabsAudioService.createSession(
      subject: subject,
      chapterNumber: chapterNumber,
      chapterTitle: chapterTitle,
      studentName: studentName,
      grade: grade,
    );

    if (context.mounted) Navigator.pop(context);

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ElevenLabsLearningScreen(
            conversationId: response.conversationId,
            conversationToken: response.conversationToken,
            chapterTitle: chapterTitle,
            subject: subject,
            chapterNumber: chapterNumber,
            studentName: studentName,
          ),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) Navigator.pop(context);
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Connection Error'),
          content: Text('Unable to start audio lesson.\n\nError: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}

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
            // Breadcrumb
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Dashboard', style: TextStyle(fontSize: 14, color: Color(0xFF4E7FFF))),
                ),
                const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Grade 7', style: TextStyle(fontSize: 14, color: Color(0xFF4E7FFF))),
                ),
                const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                GestureDetector(
                  onTap: () {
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

            // EXISTING: 3 Learning Mode Cards (UNCHANGED)
            Row(
              children: [
                // Read Mode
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
                
                // Ask Li
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AILearningScreen(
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
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.chat_bubble_outline, size: 32, color: Color(0xFF10B981)),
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
                const SizedBox(width: 12),
                
                // Learn with Li - NOW UPDATED to support both Video and Audio
                Expanded(
                  child: GestureDetector(
                    onTap: () => _launchLiTeacher(context),  // NEW: Uses new decision logic
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF3E8FF), Color(0xFFFCE7F3)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF8B5CF6).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.school, size: 32, color: Color(0xFF8B5CF6)),
                          SizedBox(height: 8),
                          Text(
                            'Learn with Li',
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

            // Chapter Sections (ALL UNCHANGED)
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
