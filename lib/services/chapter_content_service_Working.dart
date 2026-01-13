// FILE: lib/services/chapter_content_service.dart
// COMPLETE: All methods for Quiz, Plus Points, and all sections

import 'dart:convert';
import 'package:flutter/services.dart';

class ChapterContentService {
  /// Get section content from JSON file
  static Future<String?> getSectionContent({
    required int grade,
    required String subject,
    required int chapterNumber,
    required String sectionKey,
  }) async {
    try {
      final subjectCode = subject.substring(0, 3).toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      print('📖 Loading: $filePath, Section: $sectionKey');
      
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);
      
      // Extract specific section from the "sections" object
      print('📖 Loading section: $sectionKey');

      final sectionData = jsonData['sections']?[sectionKey];

      print('📦 Section data type: ${sectionData?['type']}');

      
      if (sectionData == null) {
        print('❌ Section "$sectionKey" not found in file');
        return null;
      }
      
      // Return section as JSON string for JsonContentRenderer
      final sectionJson = json.encode(sectionData);
      print('✅ Loaded section: ${sectionJson.length} characters');
      
      return sectionJson;
      
    } catch (e) {
      print('❌ Error loading section content: $e');
      return null;
    }
  }
  
  /// Get quiz questions from JSON file
  static Future<List<Map<String, dynamic>>?> getQuizQuestions({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.substring(0, 3).toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      print('📖 Loading Quiz: $filePath');
      
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);
      
      // Extract quiz data
      final quizData = jsonData['sections']?['quiz'];
      
      if (quizData == null) {
        print('❌ Quiz not found in file');
        return null;
      }
      
      // Extract questions array
      final questions = quizData['questions'] as List?;
      
      if (questions == null || questions.isEmpty) {
        print('❌ No questions found in quiz');
        return null;
      }
      
      // Convert to required format
      final quizQuestions = questions.map((q) {
        final optionsMap = <String, String>{};
        final optionsList = q['options'] as List;
        
        for (var option in optionsList) {
          optionsMap[option['key']] = option['text'];
        }
        
        return {
          'id': q['id'],
          'question': q['question_text'],
          'options': optionsMap,
          'correct_answer': q['correct_answer'],
          'explanation': q['explanation'],
          'difficulty': q['difficulty'],
          'concept': q['concept'],
        };
      }).toList();
      
      print('✅ Loaded ${quizQuestions.length} quiz questions');
      return quizQuestions;
      
    } catch (e) {
      print('❌ Error loading quiz: $e');
      return null;
    }
  }
  
  /// Get Plus Points topics from JSON file
  static Future<List<Map<String, dynamic>>?> getPlusPointsTopics({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.substring(0, 3).toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      print('📖 Loading Plus Points: $filePath');
      
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);
      
      // Extract plus_points data
      final plusPointsData = jsonData['sections']?['plus_points'];
      
      if (plusPointsData == null) {
        print('❌ Plus Points not found in file');
        return null;
      }
      
      // Extract items array
      final items = plusPointsData['items'] as List?;
      
      if (items == null || items.isEmpty) {
        print('❌ No topics found in Plus Points');
        return null;
      }
      
      // Convert to required format
      final topics = items.map((item) {
        final content = item['content'] as Map<String, dynamic>?;
        
        return {
          'id': item['id'],
          'title': item['title'],
          'summary': content?['summary'] ?? '',
          'key_facts': content?['key_facts'] ?? [],
          'common_mistake': content?['common_mistake'] ?? '',
          'ai_enabled': item['ai_enabled'] ?? false,
          'evaluation_ready': item['evaluation_ready'] ?? false,
        };
      }).toList();
      
      print('✅ Loaded ${topics.length} Plus Points topics');
      return topics;
      
    } catch (e) {
      print('❌ Error loading Plus Points: $e');
      return null;
    }
  }
  
  /// Get AI Mode chips from JSON file
  static Future<List<Map<String, dynamic>>?> getAIModeChips({
  required int grade,
  required String subject,
  required int chapterNumber,
}) async {
  try {
    final subjectCode = subject.substring(0, 3).toUpperCase();
    final chapterStr = chapterNumber.toString().padLeft(2, '0');
    final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
    
    print('📖 Loading AI Mode: $filePath');
    
    final jsonString = await rootBundle.loadString(filePath);
    final jsonData = json.decode(jsonString);
    
    // Look for 'chips' section (not 'ai_mode')
    final chipsData = jsonData['sections']?['chips'];
    
    if (chipsData == null) {
      print('❌ Chips section not found in file');
      return null;
    }
    
    // Extract 'items' array
    final chips = chipsData['items'] as List?;
    
    if (chips == null || chips.isEmpty) {
      print('❌ No chips found in items array');
      return null;
    }
    
    print('✅ Loaded ${chips.length} AI Mode chips');
    return chips.cast<Map<String, dynamic>>();
    
  } catch (e) {
    print('❌ Error loading AI Mode: $e');
    return null;
  }
}
  
  /// Check if content exists for a chapter
  static Future<bool> hasContent({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.substring(0, 3).toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      await rootBundle.loadString(filePath);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Get all available sections for a chapter
  static Future<List<String>> getAvailableSections({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.substring(0, 3).toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);
      
      final sections = jsonData['sections'] as Map<String, dynamic>?;
      return sections?.keys.toList() ?? [];
      
    } catch (e) {
      print('Error getting sections: $e');
      return [];
    }
  }
  
  /// Get chapter metadata
  static Future<Map<String, dynamic>?> getChapterMetadata({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.substring(0, 3).toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);
      
      return jsonData['metadata'] as Map<String, dynamic>?;
      
    } catch (e) {
      print('Error getting metadata: $e');
      return null;
    }
  }
}
