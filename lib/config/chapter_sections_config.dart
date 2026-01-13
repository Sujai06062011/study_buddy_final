// FILE: lib/config/chapter_sections_config.dart
// CONFIGURABLE: Add/remove/reorder sections here

import 'package:flutter/material.dart';
import '../models/section_config.dart';

class ChapterSectionsConfig {
  // CONFIGURABLE: Define all chapter sections here
  // To add a new section: just add a new SectionConfig entry
  // To remove a section: delete or comment out the entry
  // Order here = display order in UI
  
  static const List<SectionConfig> sections = [
    SectionConfig(
      key: 'read_mode',
      title: 'Read Mode',
      subtitle: 'Read and learn chapter content',
      icon: Icons.menu_book,
      iconColor: Color(0xFF4E7FFF),
      backgroundColor: Color(0xFFEFF6FF),
      completionType: CompletionType.markComplete,
      weight: 50,
    ),
    SectionConfig(
      key: 'simple_overview',
      title: 'Simple Overview',
      subtitle: 'Quick understanding of the chapter',
      icon: Icons.auto_awesome,
      iconColor: Color(0xFF8B5CF6),
      backgroundColor: Color(0xFFE9D5FF),
      completionType: CompletionType.markComplete,
      weight: 10,
    ),
    SectionConfig(
      key: 'pre_requisite',
      title: 'Pre-Requisites',
      subtitle: 'Review basics before diving in',
      icon: Icons.school_outlined,
      iconColor: Color(0xFFF59E0B),
      backgroundColor: Color(0xFFFEF3C7),
      completionType: CompletionType.markComplete,
      weight: 5,
    ),
    SectionConfig(
      key: 'must_know',
      title: 'Must-Know Concepts',
      subtitle: 'Core concepts for this chapter',
      icon: Icons.star_outline,
      iconColor: Color(0xFF4E7FFF),
      backgroundColor: Color(0xFFDBEAFE),
      completionType: CompletionType.markComplete,
      weight: 5,
    ),
    SectionConfig(
      key: 'good_to_know',
      title: 'Good-to-Know Concepts',
      subtitle: 'Additional insights and details',
      icon: Icons.lightbulb_outline,
      iconColor: Color(0xFF10B981),
      backgroundColor: Color(0xFFD1FAE5),
      completionType: CompletionType.markComplete,
      weight: 5,
    ),
    SectionConfig(
      key: 'industry_insights',
      title: 'Industry Insights',
      subtitle: 'Beyond the Classroom: See Concepts in Action',
      icon: Icons.business_outlined,
      iconColor: Color(0xFF6B7280),
      backgroundColor: Color(0xFFF3F4F6),
      completionType: CompletionType.markComplete,
      weight: 5,
    ),
    SectionConfig(
      key: 'quiz',
      title: 'Take Quiz',
      subtitle: 'Test Your Knowledge',
      icon: Icons.quiz_outlined,
      iconColor: Color(0xFF06B6D4),
      backgroundColor: Color(0xFFCFFAFE),
      completionType: CompletionType.finishQuiz,
      weight: 10,
    ),
    SectionConfig(
      key: 'plus_points',
      title: 'Plus Points',
      subtitle: 'Get My Score',
      icon: Icons.stars_outlined,
      iconColor: Color(0xFFEC4899),
      backgroundColor: Color(0xFFFCE7F3),
      completionType: CompletionType.submitEvaluation,
      weight: 10,
    ),
    SectionConfig(
      key: 'interactive_diagram',
      title: 'Interactive Diagrams',
      subtitle: 'Visualize Concepts',
      icon: Icons.account_tree_outlined,
      iconColor: Color(0xFF8B5CF6),
      backgroundColor: Color(0xFFF3E8FF),
      completionType: CompletionType.opened,
      weight: 0, // Optional section, no weight
    ),
  ];

  // Get total weight (for progress calculation)
  static int getTotalWeight() {
    return sections.fold(0, (sum, section) => sum + section.weight);
  }

  // Get section by key
  static SectionConfig? getSectionByKey(String key) {
    try {
      return sections.firstWhere((section) => section.key == key);
    } catch (e) {
      return null;
    }
  }

  // Get all section keys (for initialization)
  static List<String> getAllSectionKeys() {
    return sections.map((section) => section.key).toList();
  }
}
