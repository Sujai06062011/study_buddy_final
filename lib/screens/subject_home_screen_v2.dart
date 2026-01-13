// FILE: lib/screens/subject_home_screen_v2.dart
// UPDATED: Click chapter card navigates to chapter home screen

import 'package:flutter/material.dart';
import '../services/curriculum_service.dart';
import '../services/chapter_progress_service.dart';
import '../models/curriculum_models.dart';
import '../widgets/collapsible_chapter_card.dart';
import '../config/chapter_sections_config.dart';
import 'chapter_home_screen.dart';
import 'simple_overview_screen.dart';
import 'chapter_section_screen.dart';
import 'reading_view_screen.dart';
import 'quiz_screen.dart';
import 'plus_points_screen.dart';
import 'photosynthesis_learning_advanced.dart';

class SubjectHomeScreenV2 extends StatefulWidget {
  final int gradeNumber;
  final String subject;
  final String icon;
  final Color color;

  const SubjectHomeScreenV2({
    Key? key,
    required this.gradeNumber,
    required this.subject,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  State<SubjectHomeScreenV2> createState() => _SubjectHomeScreenV2State();
}

class _SubjectHomeScreenV2State extends State<SubjectHomeScreenV2> {
  final ChapterProgressService _progressService = ChapterProgressService();
  
  List<Chapter> _chapters = [];
  Map<int, Map<String, dynamic>> _chaptersProgress = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Load chapters
    final chapters = await CurriculumService.getChapters(
      widget.gradeNumber,
      widget.subject,
    );

    // Load progress for each chapter
    final Map<int, Map<String, dynamic>> chaptersProgress = {};
    for (var chapter in chapters) {
      final percentage = await _progressService.getProgressPercentage(
        widget.subject,
        chapter.number,
      );
      final completedCount = await _progressService.getCompletedSectionsCount(
        widget.subject,
        chapter.number,
      );
      final totalCount = _progressService.getTotalSectionsCount();
      final status = await _progressService.getChapterStatus(
        widget.subject,
        chapter.number,
      );
      final sectionProgress = await _progressService.getChapterProgress(
        widget.subject,
        chapter.number,
      );

      chaptersProgress[chapter.number] = {
        'percentage': percentage,
        'completed': completedCount,
        'total': totalCount,
        'status': status,
        'sections': sectionProgress,
      };
    }

    if (mounted) {
      setState(() {
        _chapters = chapters;
        _chaptersProgress = chaptersProgress;
        _isLoading = false;
      });
    }
  }

  // NEW: Navigate to chapter home screen
  void _onChapterTap(int chapterNumber, String chapterTitle) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChapterHomeScreen(
          subject: widget.subject,
          chapterNumber: chapterNumber,
          chapterTitle: chapterTitle,
          color: widget.color,
        ),
      ),
    );
    // Reload progress after returning
    _loadData();
  }

  void _onSectionTap(int chapterNumber, String chapterTitle, String sectionKey) async {
    final section = ChapterSectionsConfig.getSectionByKey(sectionKey);
    if (section == null) return;

    // Mark as complete on navigation if it's an "opened" type
    if (section.marksCompleteOnOpen) {
      await _progressService.markSectionComplete(
        widget.subject,
        chapterNumber,
        sectionKey,
        skipUndo: true,
      );
    }

    // Navigate to appropriate screen
    Widget? screen;
    switch (sectionKey) {
      case 'read_mode':
        screen = ReadingViewScreen(
          subject: widget.subject,
          chapterNumber: chapterNumber,
          chapterTitle: chapterTitle,
        );
        break;
      case 'simple_overview':
        screen = SimpleOverviewScreen(
          chapterTitle: chapterTitle,
          subject: widget.subject,
          chapterNumber: chapterNumber,
        );
        break;
      case 'pre_requisite':
      case 'must_know':
      case 'good_to_know':
      case 'industry_insights':
        screen = ChapterSectionScreen(
          chapterTitle: chapterTitle,
          sectionType: section.title,
          subtitle: section.subtitle,
          subject: widget.subject,
          chapterNumber: chapterNumber,
        );
        break;
      case 'quiz':
        screen = QuizScreen(
          chapterTitle: chapterTitle,
          subject: widget.subject,
          chapterNumber: chapterNumber,
        );
        break;
      case 'plus_points':
        screen = PlusPointsScreen(
          subject: widget.subject,
          chapterNumber: chapterNumber,
          chapterTitle: chapterTitle,
        );
        break;
      case 'interactive_diagram':
        screen = PhotosynthesisLearningAdvanced();
        break;
    }

    if (screen != null && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen!),
      );
      // Reload progress after returning
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.subject),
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
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Dashboard',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4E7FFF),
                          ),
                        ),
                      ),
                      const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          'Grade ${widget.gradeNumber}',
                          style: const TextStyle(fontSize: 14, color: Color(0xFF4E7FFF)),
                        ),
                      ),
                      const Text(' > ', style: TextStyle(color: Color(0xFF6B7280))),
                      Text(
                        widget.subject,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1F1F1F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Chapters List
                  if (_chapters.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          'No chapters available for this subject',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    )
                  else
                    ..._chapters.map((chapter) {
                      final progress = _chaptersProgress[chapter.number] ?? {
                        'percentage': 0,
                        'completed': 0,
                        'total': 9,
                        'status': 'not_started',
                        'sections': {},
                      };

                      return CollapsibleChapterCard(
                        chapterNumber: chapter.number,
                        chapterTitle: chapter.title,
                        progressPercentage: progress['percentage'],
                        completedSections: progress['completed'],
                        totalSections: progress['total'],
                        sectionProgress: progress['sections'],
                        status: progress['status'],
                        onChapterTap: () => _onChapterTap(
                          chapter.number,
                          chapter.title,
                        ), // NEW: Navigate to chapter home
                        onSectionTap: (sectionKey) => _onSectionTap(
                          chapter.number,
                          chapter.title,
                          sectionKey,
                        ),
                      );
                    }).toList(),
                ],
              ),
            ),
    );
  }
}
