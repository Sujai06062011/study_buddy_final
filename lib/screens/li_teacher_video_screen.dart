// FILE: lib/screens/li_teacher_video_screen_simple.dart
// Gloria (Li Teacher) Video Lesson Screen - SIMPLE VERSION
// Uses url_launcher instead of WebView (easier setup)

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/tavus_api_service.dart';
import '../services/chapter_progress_service.dart';
import '../services/achievement_service.dart';

class LiTeacherVideoScreen extends StatefulWidget {
  final String conversationUrl;
  final String conversationId;
  final String chapterTitle;
  final String subject;
  final int chapterNumber;
  final String? studentName;

  const LiTeacherVideoScreen({
    Key? key,
    required this.conversationUrl,
    required this.conversationId,
    required this.chapterTitle,
    required this.subject,
    required this.chapterNumber,
    this.studentName,
  }) : super(key: key);

  @override
  State<LiTeacherVideoScreen> createState() => _LiTeacherVideoScreenState();
}

class _LiTeacherVideoScreenState extends State<LiTeacherVideoScreen> {
  final ChapterProgressService _progressService = ChapterProgressService();
  final AchievementService _achievementService = AchievementService();
  
  bool _hasLaunched = false;
  int _sessionDuration = 0;
  DateTime? _sessionStartTime;

  @override
  void initState() {
    super.initState();
    _sessionStartTime = DateTime.now();
    _startSessionTimer();
    // Launch lesson after a short delay to ensure UI is ready
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _launchLesson();
      }
    });
  }

  void _startSessionTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _sessionStartTime != null) {
        setState(() {
          _sessionDuration = DateTime.now().difference(_sessionStartTime!).inSeconds;
        });
        _startSessionTimer();
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _launchLesson() async {
    if (_hasLaunched) return;
    
    final uri = Uri.parse(widget.conversationUrl);
    
    try {
      print('🚀 Launching Tavus lesson: ${widget.conversationUrl}');
      
      // Try to launch the URL
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // Opens in browser
      );
      
      if (mounted) {
        setState(() {
          _hasLaunched = true;
        });
        
        if (launched) {
          print('✅ Lesson launched successfully');
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lesson opened in browser!'),
              backgroundColor: Color(0xFF10B981),
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          print('❌ Failed to launch URL');
          _showError('Unable to open lesson in browser. Please try copying the URL manually.');
        }
      }
    } catch (e) {
      print('❌ Exception launching lesson: $e');
      if (mounted) {
        _showError('Error launching lesson. You may need to open the link in a browser manually.');
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to chapter screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _endSession({bool markComplete = false}) async {
    final duration = _sessionDuration;
    
    // End Tavus conversation
    try {
      await TavusApiService.endLesson(conversationId: widget.conversationId);
      print('✅ Tavus lesson ended');
    } catch (e) {
      print('Error ending Tavus lesson: $e');
    }

    // Mark as complete if requested and session was substantial (> 2 minutes)
    if (markComplete && duration > 120) {
      try {
        await _progressService.markSectionComplete(
          widget.subject,
          widget.chapterNumber,
          'learn_with_li',
        );

        // Award points based on duration
        int points = 10;
        if (duration > 600) points = 20; // 10+ minutes = 20 points
        else if (duration > 300) points = 15; // 5+ minutes = 15 points

        if (mounted) {
          await _achievementService.awardPoints(
            points,
            context,
            message: 'Learned with Li! 🎓',
          );
        }
      } catch (e) {
        print('Error marking complete: $e');
      }
    }

    // Navigate back - try multiple times to ensure it works
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<bool> _onWillPop() async {
    // Show confirmation dialog
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('End Lesson?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to end your lesson with Li?'),
            const SizedBox(height: 12),
            Text(
              'Session Duration: ${_formatDuration(_sessionDuration)}',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _sessionDuration >= 120 
                ? '✅ Great job! You\'ll earn points for this session.'
                : '⏱️ Tip: Learn for at least 2 minutes to earn points!',
              style: TextStyle(
                fontSize: 12,
                color: _sessionDuration >= 120 ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continue Learning'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('End Lesson'),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      await _endSession(markComplete: true);
      return true;  // Allow pop
    }

    return false;  // Don't pop
  }

  @override
  void dispose() {
    // Ensure session is ended when widget is disposed
    TavusApiService.endLesson(conversationId: widget.conversationId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => _onWillPop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Learn with Li',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                widget.chapterTitle,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            // Session duration indicator
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF10B981),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.timer,
                    color: Color(0xFF10B981),
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDuration(_sessionDuration),
                    style: const TextStyle(
                      color: Color(0xFF10B981),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(  // ADD THIS
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gloria Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: const Icon(
                    Icons.video_call,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Title
                const Text(
                  'Learning with Gloria',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Subtitle
                Text(
                  _hasLaunched 
                    ? 'Video lesson opened in your browser' 
                    : 'Opening video lesson...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF6B7280),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Instructions Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: Color(0xFFF59E0B),
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'How to Learn with Li',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildInstructionItem('💬', 'Ask Gloria questions about the chapter'),
                      _buildInstructionItem('🎤', 'Speak clearly into your microphone'),
                      _buildInstructionItem('📸', 'Allow camera and microphone access'),
                      _buildInstructionItem('⏱️', 'Learn for at least 2 minutes to earn points'),
                      _buildInstructionItem('🎓', 'Gloria will explain concepts step by step'),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Action Buttons
                if (_hasLaunched) ...[
                  // Copy Link Button
                  ElevatedButton.icon(
                    onPressed: () {
                      // Copy URL to clipboard (you'll need to add clipboard package)
                      // For now, just show the URL
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Lesson Link'),
                          content: SelectableText(
                            widget.conversationUrl,
                            style: const TextStyle(fontSize: 12),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _launchLesson();
                              },
                              child: const Text('Open Again'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.link),
                    label: const Text('Copy Link'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B7280),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _launchLesson,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reopen Lesson'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _onWillPop(),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Mark Complete & Exit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF10B981),
                      side: const BorderSide(color: Color(0xFF10B981), width: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
                
                const SizedBox(height: 24),
                
                // Info Text
                const Text(
                  'Your lesson is running in another window',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9CA3AF),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
