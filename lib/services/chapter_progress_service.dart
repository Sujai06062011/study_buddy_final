// FILE: lib/services/chapter_progress_service.dart
// UPDATED: Added undo feature and dynamic section support

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../config/chapter_sections_config.dart';

class ChapterProgressService {
  static final ChapterProgressService _instance = ChapterProgressService._internal();
  factory ChapterProgressService() => _instance;
  ChapterProgressService._internal();

  // Store pending completion (for undo feature)
  Map<String, bool>? _pendingCompletion;
  String? _pendingKey;

  // Get progress key for a specific chapter
  String _getProgressKey(String subject, int chapterNumber) {
    return 'chapter_progress_${subject.toLowerCase()}_$chapterNumber';
  }

  // Initialize progress for a chapter with all sections from config
  Map<String, bool> _getDefaultProgress() {
    final Map<String, bool> progress = {};
    for (var section in ChapterSectionsConfig.sections) {
      progress[section.key] = false;
    }
    return progress;
  }

  // Get chapter progress data
  Future<Map<String, bool>> getChapterProgress(String subject, int chapterNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getProgressKey(subject, chapterNumber);
    final progressJson = prefs.getString(key);
    
    if (progressJson != null) {
      final Map<String, dynamic> decoded = json.decode(progressJson);
      final progress = decoded.map((key, value) => MapEntry(key, value as bool));
      
      // Merge with default to ensure all new sections are included
      final defaultProgress = _getDefaultProgress();
      defaultProgress.addAll(progress);
      return defaultProgress;
    }
    
    // Return default (all false)
    return _getDefaultProgress();
  }

  // Mark a section as complete (with undo support)
  Future<void> markSectionComplete(
    String subject,
    int chapterNumber,
    String sectionKey, {
    bool skipUndo = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getProgressKey(subject, chapterNumber);
    
    // Get current progress
    final progress = await getChapterProgress(subject, chapterNumber);
    
    // Store for undo if not skipping
    if (!skipUndo) {
      _pendingKey = key;
      _pendingCompletion = Map.from(progress);
    }
    
    // Update the section
    progress[sectionKey] = true;
    
    // Save back
    await prefs.setString(key, json.encode(progress));
  }

  // Undo last completion
  Future<bool> undoLastCompletion() async {
    if (_pendingKey == null || _pendingCompletion == null) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingKey!, json.encode(_pendingCompletion!));
    
    _pendingKey = null;
    _pendingCompletion = null;
    
    return true;
  }

  // Clear pending undo
  void clearPendingUndo() {
    _pendingKey = null;
    _pendingCompletion = null;
  }

  // Calculate progress percentage for a chapter (using configured weights)
  Future<int> getProgressPercentage(String subject, int chapterNumber) async {
    final progress = await getChapterProgress(subject, chapterNumber);
    
    int totalProgress = 0;
    int totalWeight = 0;
    
    for (var section in ChapterSectionsConfig.sections) {
      totalWeight += section.weight;
      if (progress[section.key] == true) {
        totalProgress += section.weight;
      }
    }
    
    if (totalWeight == 0) return 0;
    return ((totalProgress / totalWeight) * 100).round();
  }

  // Get completed sections count
  Future<int> getCompletedSectionsCount(String subject, int chapterNumber) async {
    final progress = await getChapterProgress(subject, chapterNumber);
    return progress.values.where((completed) => completed).length;
  }

  // Get total sections count
  int getTotalSectionsCount() {
    return ChapterSectionsConfig.sections.length;
  }

  // Check if a specific section is complete
  Future<bool> isSectionComplete(
    String subject,
    int chapterNumber,
    String sectionKey,
  ) async {
    final progress = await getChapterProgress(subject, chapterNumber);
    return progress[sectionKey] ?? false;
  }

  // Reset chapter progress (for testing)
  Future<void> resetChapterProgress(String subject, int chapterNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getProgressKey(subject, chapterNumber);
    await prefs.remove(key);
  }

  // Get all chapter progress for a subject
  Future<Map<int, int>> getAllChapterProgress(String subject) async {
    final Map<int, int> allProgress = {};
    
    // Check first 20 chapters (adjust as needed)
    for (int i = 1; i <= 20; i++) {
      final percentage = await getProgressPercentage(subject, i);
      allProgress[i] = percentage;
    }
    
    return allProgress;
  }

  // Get chapter status (completed, in_progress, not_started)
  Future<String> getChapterStatus(String subject, int chapterNumber) async {
    final percentage = await getProgressPercentage(subject, chapterNumber);
    
    if (percentage == 100) {
      return 'completed';
    } else if (percentage > 0) {
      return 'in_progress';
    } else {
      return 'not_started';
    }
  }
}
