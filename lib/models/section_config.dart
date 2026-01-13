// FILE: lib/models/section_config.dart
// Section configuration model for chapter sections

import 'package:flutter/material.dart';

enum CompletionType {
  markComplete,      // Simple button click (Read Mode, Overview, etc.)
  finishQuiz,        // Quiz completion triggers it
  submitEvaluation,  // Plus Points submission
  opened,            // Just navigation counts (Interactive Diagram)
}

class SectionConfig {
  final String key;                    // Storage key (e.g., 'read_mode')
  final String title;                  // Display title
  final IconData icon;                 // Section icon
  final Color iconColor;               // Icon color
  final Color backgroundColor;         // Card background color
  final CompletionType completionType; // How to mark complete
  final int weight;                    // Weight for progress calculation
  final String subtitle;               // Section subtitle

  const SectionConfig({
    required this.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.completionType,
    required this.weight,
    required this.subtitle,
  });

  // Check if section should be marked complete on navigation
  bool get marksCompleteOnOpen => completionType == CompletionType.opened;

  // Get completion action text
  String get completionActionText {
    switch (completionType) {
      case CompletionType.markComplete:
        return 'Mark Complete';
      case CompletionType.finishQuiz:
        return 'Finish Quiz';
      case CompletionType.submitEvaluation:
        return 'Submit for Evaluation';
      case CompletionType.opened:
        return 'View';
    }
  }
}
