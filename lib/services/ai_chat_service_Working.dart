// FILE: lib/services/ai_chat_service.dart
// FIXED: Better validation for selected text + Added 'process' to keywords

import 'dart:convert';
import 'package:http/http.dart' as http;

class AIChatService {
  // CONFIGURATION: Switch between local and Firebase
  static const bool USE_FIREBASE = true;
  
  // Validation strategy toggle (can be changed via settings)
  static bool useLLMValidation = true; // Default: Use LLM validation
  
  // Firebase Cloud Function URL
  static const String FIREBASE_URL = 'https://us-central1-studybudypoc.cloudfunctions.net';
  
  // Local server URL (for testing)
  static const String LOCAL_URL = 'http://127.0.0.1:5001/api';
  
  // Select URL based on configuration
  static String get BASE_URL => USE_FIREBASE ? FIREBASE_URL : LOCAL_URL;
  static String get CHAT_ENDPOINT => USE_FIREBASE ? '/ai_chat' : '/chat';
  static String get VALIDATE_ENDPOINT => USE_FIREBASE ? '/validate_question' : '/validate';
  
  // Subject-related keywords for local validation
  static const Map<String, List<String>> subjectKeywords = {
    'Science': [
      // Biology
      'plant', 'animal', 'cell', 'energy', 'photosynthesis', 'respiration',
      'nutrition', 'food', 'chlorophyll', 'oxygen', 'carbon', 'dioxide',
      'water', 'light', 'leaf', 'root', 'stem', 'flower', 'seed',
      'organ', 'tissue', 'system', 'bacteria', 'virus', 'disease',
      // Chemistry
      'acid', 'base', 'chemical', 'reaction', 'element', 'compound', 'mixture',
      'molecule', 'atom', 'ion', 'solution', 'solvent', 'solute',
      // Physics
      'force', 'motion', 'speed', 'gravity', 'friction', 'pressure',
      'electricity', 'magnet', 'circuit', 'current', 'voltage',
      // General
      'process', 'method', 'function', 'structure', 'substance',
      'heat', 'temperature', 'weather', 'climate', 'environment',
      'autotroph', 'heterotroph', 'producer', 'consumer', 'decomposer',
      'ecosystem', 'habitat', 'population', 'community', 'biosphere',
    ],
    'Mathematics': [
      'number', 'digit', 'add', 'subtract', 'multiply', 'divide',
      'fraction', 'decimal', 'percent', 'ratio', 'proportion',
      'equation', 'solve', 'calculate', 'formula', 'expression',
      'geometry', 'triangle', 'circle', 'square', 'rectangle',
      'angle', 'area', 'perimeter', 'volume', 'shape',
      'algebra', 'variable', 'factor', 'prime', 'composite',
    ],
    'English': [
      'word', 'sentence', 'paragraph', 'grammar', 'noun', 'verb',
      'adjective', 'adverb', 'pronoun', 'punctuation', 'comma',
      'story', 'poem', 'essay', 'letter', 'writing', 'reading',
      'meaning', 'synonym', 'antonym', 'tense', 'subject', 'predicate',
    ],
    'Social Studies': [
      'history', 'geography', 'culture', 'society', 'government',
      'country', 'state', 'city', 'map', 'continent', 'ocean',
      'river', 'mountain', 'climate', 'population', 'economy',
      'trade', 'war', 'independence', 'freedom', 'rights',
    ],
  };
  
  /// Validates question locally (fast, free)
  /// FIXED: Now accepts single words from text selection
  static bool validateQuestionLocal(String question, String subject, String grade) {
    // Basic checks
    if (question.trim().isEmpty) return false;
    if (question.trim().length < 2) return false; // Allow 2+ characters (for "CO2", etc.)

    
    // Check for inappropriate content (basic filter)
    final inappropriate = ['bad', 'stupid', 'hate', 'kill'];
    final lowerQuestion = question.toLowerCase();
    if (inappropriate.any((word) => lowerQuestion.contains(word))) {
      return false;
    }
    
    // Check if question contains subject-related keywords
    final keywords = subjectKeywords[subject] ?? [];
    final questionWords = lowerQuestion.split(RegExp(r'\s+'));
    
    // Allow if:
    // 1. Contains question words (what, why, how, etc.)
    // 2. Contains subject keywords (process, plant, cell, etc.)
    // 3. Is a short selection (1-3 words) - likely from text selection, assume valid
    final questionIndicators = [
      'what', 'why', 'how', 'when', 'where', 'which', 'who',
      'explain', 'define', 'describe', 'tell', 'about', 'mean',
      'difference', 'between', 'compare', 'example', 'examples'
    ];
    
    final hasQuestionIndicator = questionIndicators.any((word) => lowerQuestion.contains(word));
    final hasSubjectKeyword = questionWords.any((word) => keywords.contains(word));
    final isShortSelection = questionWords.length <= 3; // Likely from text selection
    
    // Accept if any condition is true
    return hasQuestionIndicator || hasSubjectKeyword || isShortSelection;
  }
  
  /// Validates question using LLM (accurate, costs money)
  static Future<ValidationResult> validateQuestionWithLLM({
    required String question,
    required String subject,
    required String grade,
    required String chapter,
  }) async {
    try {
      final requestBody = {
        "question": question,
        "subject": subject,
        "grade": grade,
        "chapter": chapter,
      };

      final fullUrl = '$BASE_URL$VALIDATE_ENDPOINT';
      print('🔍 LLM Validation Request to: $fullUrl');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return ValidationResult.fromJson(data);
      } else {
        // Fallback to local validation if API fails
        print('⚠️ LLM API returned ${response.statusCode}, using local validation');
        return ValidationResult(
          isValid: validateQuestionLocal(question, subject, grade),
          reason: 'API error, using local validation',
        );
      }
    } catch (e) {
      print('⚠️ LLM Validation error, falling back to local: $e');
      return ValidationResult(
        isValid: validateQuestionLocal(question, subject, grade),
        reason: 'Error calling validation API, using local validation',
      );
    }
  }
  
  /// Main validation method (uses configured strategy)
  static Future<ValidationResult> validateQuestion({
    required String question,
    required String subject,
    required String grade,
    required String chapter,
  }) async {
    if (useLLMValidation) {
      // Use LLM validation
      return await validateQuestionWithLLM(
        question: question,
        subject: subject,
        grade: grade,
        chapter: chapter,
      );
    } else {
      // Use local validation (fast)
      final isValid = validateQuestionLocal(question, subject, grade);
      return ValidationResult(
        isValid: isValid,
        reason: isValid 
            ? 'Question looks relevant to $subject'
            : 'Please ask a question related to $subject for Grade $grade',
      );
    }
  }
  
  /// Asks question and gets AI response
  /// CONTEXT: Passes full hierarchy + chapter name for better answers
  static Future<ChatResponse> askQuestion({
    required String question,
    required String grade,
    required String subject,
    required String chapter,
    String? chapterName,
    String? previousContext,
  }) async {
    try {
      final requestBody = {
        "question": question,
        "grade": grade,
        "subject": subject,
        "chapter": chapter,
        "chapter_name": chapterName ?? chapter,
        "context": previousContext ?? "",
      };

      final fullUrl = '$BASE_URL$CHAT_ENDPOINT';
      print('🤖 AI Chat Request to: $fullUrl');
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📊 Response Status: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return ChatResponse.fromJson(data);
      } else {
        throw Exception('Failed to get response: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error calling AI chat API: $e');
      throw Exception('Error calling AI chat API: $e');
    }
  }
  
  /// Mock response for testing without backend
  static Future<ChatResponse> askQuestionMock({
    required String question,
    required String grade,
    required String subject,
    required String chapter,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    return ChatResponse(
      answer: '''
Great question! Let me explain:

${question.contains('what') ? 'This is about' : 'To understand this,'} we need to look at the key concepts in $chapter.

Here are the main points:
1. The process involves multiple steps
2. Each step is important for the overall function
3. Understanding this helps with other topics too

Would you like me to explain any specific part in more detail?
''',
      confidence: 0.85,
      relatedTopics: ['Topic A', 'Topic B', 'Topic C'],
    );
  }
}

/// Model for validation result
class ValidationResult {
  final bool isValid;
  final String reason;

  ValidationResult({
    required this.isValid,
    required this.reason,
  });

  factory ValidationResult.fromJson(Map<String, dynamic> json) {
    return ValidationResult(
      isValid: json['is_valid'] as bool,
      reason: json['reason'] as String? ?? '',
    );
  }
}

/// Model for chat response
class ChatResponse {
  final String answer;
  final double? confidence;
  final List<String>? relatedTopics;

  ChatResponse({
    required this.answer,
    this.confidence,
    this.relatedTopics,
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      answer: json['answer'] as String,
      confidence: json['confidence'] as double?,
      relatedTopics: json['related_topics'] != null
          ? List<String>.from(json['related_topics'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'answer': answer,
      'confidence': confidence,
      'related_topics': relatedTopics,
    };
  }
}