// FILE: lib/screens/chapter_section_screen.dart
// UNIVERSAL: Works for Pre-Requisites, Must-Know, Good-to-Know, Industry Insights

import 'package:flutter/material.dart';
import '../services/chapter_progress_service.dart';
import '../services/chapter_content_service.dart';
import '../services/auth_service.dart';
import '../services/achievement_service.dart';
import '../widgets/content_viewer_widget.dart';
import '../config/chapter_sections_config.dart';

class ChapterSectionScreen extends StatefulWidget {
  final String chapterTitle;
  final String sectionType;
  final String subtitle;
  final String subject;
  final int chapterNumber;

  const ChapterSectionScreen({
    Key? key,
    required this.chapterTitle,
    required this.sectionType,
    required this.subtitle,
    required this.subject,
    required this.chapterNumber,
  }) : super(key: key);

  @override
  State<ChapterSectionScreen> createState() => _ChapterSectionScreenState();
}

class _ChapterSectionScreenState extends State<ChapterSectionScreen> {
  final ChapterProgressService _progressService = ChapterProgressService();
  final AchievementService _achievementService = AchievementService();
  final GlobalKey _contentViewerKey = GlobalKey<ContentViewerWidgetState>();
  
  bool _isCompleted = false;
  bool _isLoading = true;
  String _content = '';
  int _userGrade = 7;
  bool _hasContent = false;
  String _sectionKey = '';
  bool _showMiniPlayer = false; // Track mini player visibility

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final grade = AuthService.getCurrentUserGrade() ?? 7;
    setState(() => _userGrade = grade);
    
    _sectionKey = _getSectionKey();
    
    await _loadContent();
    await _loadCompletionStatus();
  }

  String _getSectionKey() {
    final section = ChapterSectionsConfig.sections.firstWhere(
      (s) => s.title == widget.sectionType,
      orElse: () => ChapterSectionsConfig.sections.first,
    );
    return section.key;
  }

  Future<void> _loadContent() async {
    final content = await ChapterContentService.getSectionContent(
      grade: _userGrade,
      subject: widget.subject,
      chapterNumber: widget.chapterNumber,
      sectionKey: _sectionKey,
    );

    if (mounted) {
      setState(() {
        if (content != null && content.isNotEmpty) {
          _content = content;
          _hasContent = true;
        } else {
          _content = 'Content not available for this chapter.';
          _hasContent = false;
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCompletionStatus() async {
    final isComplete = await _progressService.isSectionComplete(
      widget.subject,
      widget.chapterNumber,
      _sectionKey,
    );
    if (mounted) {
      setState(() => _isCompleted = isComplete);
    }
  }

  Future<void> _markComplete() async {
    if (_isCompleted) return;
    
    setState(() => _isCompleted = true);
    
    // Stop reading if active
    final viewerState = _contentViewerKey.currentState as ContentViewerWidgetState?;
    if (viewerState != null && viewerState.isReading) {
      await viewerState.stopReadAloud();
    }

    await _progressService.markSectionComplete(
      widget.subject,
      widget.chapterNumber,
      _sectionKey,
    );

    if (mounted) {
      await _achievementService.awardPoints(
        5,
        context,
        message: '${widget.sectionType} Complete! 📚',
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.sectionType} marked as complete!'),
          backgroundColor: const Color(0xFF10B981),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleReadAloud() async {
    final viewerState = _contentViewerKey.currentState as ContentViewerWidgetState?;
    if (viewerState != null) {
      if (viewerState.isReading) {
        await viewerState.stopReadAloud();
      } else {
        await viewerState.startReadAloud();
      }
      // Update mini player visibility
      setState(() {
        _showMiniPlayer = viewerState.showMiniPlayer;
      });
      // Keep checking state
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {
            _showMiniPlayer = viewerState.showMiniPlayer;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewerState = _contentViewerKey.currentState as ContentViewerWidgetState?;
    final isReading = viewerState?.isReading ?? false;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () async {
            // Stop reading before navigating back
            final viewerState = _contentViewerKey.currentState as ContentViewerWidgetState?;
            if (viewerState != null && viewerState.isReading) {
              await viewerState.stopReadAloud();
            }
            if (mounted) Navigator.pop(context);
          },
        ),
        title: Text(
          widget.sectionType,
          style: const TextStyle(color: Colors.black),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.chapterTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F1F1F),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content with all Read Mode features
                Expanded(
                  child: ContentViewerWidget(
                    key: _contentViewerKey,
                    content: _content,
                    sectionType: _sectionKey,
                    subject: widget.subject,
                    chapterNumber: widget.chapterNumber,
                    chapterTitle: widget.chapterTitle,
                    onMiniPlayerStateChanged: (isVisible) {
                      setState(() {
                        _showMiniPlayer = isVisible;
                      });
                    },
                  ),
                ),

                // Bottom Action Buttons - HIDE when mini player is visible
                if (!_showMiniPlayer)
                  Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: (_isCompleted || !_hasContent) ? null : _markComplete,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (_isCompleted || !_hasContent)
                                ? Colors.grey 
                                : const Color(0xFF10B981),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isCompleted ? Icons.check_circle : Icons.check,
                                size: 20,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isCompleted ? 'Completed' : 'Mark Complete',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _hasContent ? _handleReadAloud : null,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(
                              color: !_hasContent
                                  ? Colors.grey
                                  : isReading 
                                      ? const Color(0xFFEF4444) 
                                      : const Color(0xFF4E7FFF),
                              width: 2,
                            ),
                            backgroundColor: !_hasContent
                                ? Colors.grey[100]
                                : isReading 
                                    ? const Color(0xFFFEE2E2) 
                                    : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isReading ? Icons.stop : Icons.volume_up,
                                size: 20,
                                color: !_hasContent
                                    ? Colors.grey
                                    : isReading 
                                        ? const Color(0xFFEF4444) 
                                        : const Color(0xFF4E7FFF),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isReading ? 'Stop' : 'Read Aloud',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: !_hasContent
                                      ? Colors.grey
                                      : isReading 
                                          ? const Color(0xFFEF4444) 
                                          : const Color(0xFF4E7FFF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
