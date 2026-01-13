// FILE: lib/widgets/collapsible_chapter_card.dart
// FINAL: Arrow at top right, green dashes for completed sections

import 'package:flutter/material.dart';
import '../models/section_config.dart';
import '../config/chapter_sections_config.dart';

class CollapsibleChapterCard extends StatefulWidget {
  final int chapterNumber;
  final String chapterTitle;
  final int progressPercentage;
  final int completedSections;
  final int totalSections;
  final Map<String, bool> sectionProgress;
  final Function(String sectionKey) onSectionTap;
  final VoidCallback onChapterTap;
  final String status;

  const CollapsibleChapterCard({
    Key? key,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.progressPercentage,
    required this.completedSections,
    required this.totalSections,
    required this.sectionProgress,
    required this.onSectionTap,
    required this.onChapterTap,
    required this.status,
  }) : super(key: key);

  @override
  State<CollapsibleChapterCard> createState() => _CollapsibleChapterCardState();
}

class _CollapsibleChapterCardState extends State<CollapsibleChapterCard> {
  bool _isExpanded = false;

  Color get _cardColor {
    if (widget.status == 'completed') {
      return const Color(0xFFD1FAE5); // Green
    } else if (widget.status == 'in_progress') {
      return const Color(0xFFEFF6FF); // Blue
    } else {
      return const Color(0xFFF9FAFB); // Grey
    }
  }

  Color get _progressColor {
    if (widget.status == 'completed') {
      return const Color(0xFF10B981); // Green
    } else {
      return const Color(0xFF4E7FFF); // Blue
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.status == 'completed'
              ? const Color(0xFF10B981)
              : const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Header - Click to navigate to chapter home
          InkWell(
            onTap: widget.onChapterTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row with checkbox and arrow
                  Row(
                    children: [
                      // Chapter number and title
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chapter ${widget.chapterNumber}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.chapterTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F1F1F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Checkbox for completed
                      if (widget.status == 'completed')
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      // Arrow icon (clickable separately)
                      GestureDetector(
                        onTap: () {
                          setState(() => _isExpanded = !_isExpanded);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            _isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: const Color(0xFF6B7280),
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Dashed progress bar with green for completed
                  if (widget.status != 'not_started')
                    _buildDashedProgressBar()
                  else
                    const SizedBox.shrink(),
                  
                  const SizedBox(height: 8),
                  
                  // Progress text
                  Text(
                    widget.status == 'not_started'
                        ? 'Not started'
                        : '${widget.completedSections} of ${widget.totalSections} sections',
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.status == 'completed'
                          ? const Color(0xFF10B981)
                          : widget.status == 'in_progress'
                              ? const Color(0xFF6B7280)
                              : const Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sections list (collapsible)
          if (_isExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: ChapterSectionsConfig.sections.map((section) {
                  final isComplete = widget.sectionProgress[section.key] ?? false;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => widget.onSectionTap(section.key),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              section.icon,
                              size: 20,
                              color: isComplete
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF9CA3AF),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                section.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: isComplete
                                      ? const Color(0xFF1F1F1F)
                                      : const Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isComplete
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFD1D5DB),
                                  width: 2,
                                ),
                                color: isComplete
                                    ? const Color(0xFF10B981)
                                    : Colors.transparent,
                              ),
                              child: isComplete
                                  ? const Icon(
                                      Icons.check,
                                      size: 12,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: Color(0xFF9CA3AF),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // Build dashed progress bar with GREEN for completed sections
  Widget _buildDashedProgressBar() {
    return SizedBox(
      height: 6,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dashCount = widget.totalSections;
          final dashWidth = (constraints.maxWidth - (dashCount - 1) * 4) / dashCount;
          
          return Row(
            children: List.generate(dashCount, (index) {
              final isComplete = index < widget.completedSections;
              return Container(
                width: dashWidth,
                height: 6,
                margin: EdgeInsets.only(right: index < dashCount - 1 ? 4 : 0),
                decoration: BoxDecoration(
                  color: isComplete
                      ? const Color(0xFF10B981)  // GREEN for completed
                      : const Color(0xFFE5E7EB), // GREY for not completed
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
