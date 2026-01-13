// FILE: lib/services/ai_chat_service.dart
// UPDATED: STRICT validation for home screen to block inappropriate content

import 'dart:convert';
import 'package:http/http.dart' as http;

class AIChatService {
  // CONFIGURATION
  static const bool USE_FIREBASE = true;
  static bool useLLMValidation = true;
  
  static const String FIREBASE_URL = 'https://us-central1-studybudypoc.cloudfunctions.net';
  static const String LOCAL_URL = 'http://127.0.0.1:5001/api';
  
  static String get BASE_URL => USE_FIREBASE ? FIREBASE_URL : LOCAL_URL;
  static String get CHAT_ENDPOINT => USE_FIREBASE ? '/ai_chat' : '/chat';
  static String get VALIDATE_ENDPOINT => USE_FIREBASE ? '/validate_question' : '/validate';
  
  // STRICT INAPPROPRIATE CONTENT LIST
  static const List<String> INAPPROPRIATE_KEYWORDS = [
    // Sexual content
    'porn', 'sex', 'sexy', 'nude', 'naked', 'xxx', 'adult',
    'prostitute', 'rape', 'molest', 'pedophile', 'incest',
    // Violence
    'kill', 'murder', 'suicide', 'bomb', 'terrorist', 'weapon',
    'gun', 'shoot', 'stab', 'violence',
    // Drugs
    'drug', 'cocaine', 'marijuana', 'weed', 'heroin', 'meth',
    // Offensive
    'hate', 'racist', 'discrimination', 'stupid', 'idiot', 'damn',
    'hell', 'ass', 'bitch', 'fuck', 'shit',
  ];
  
  // Subject-related keywords for validation
  static const Map<String, List<String>> subjectKeywords = {
    'Science': [
      'plant', 'animal', 'cell', 'energy', 'photosynthesis', 'respiration',
      'nutrition', 'food', 'chlorophyll', 'oxygen', 'carbon', 'dioxide',
      'water', 'light', 'leaf', 'root', 'stem', 'flower', 'seed',
      'organ', 'tissue', 'system', 'bacteria', 'virus', 'disease',
      'acid', 'base', 'chemical', 'reaction', 'element', 'compound',
      'force', 'motion', 'speed', 'gravity', 'friction', 'pressure',
      'electricity', 'magnet', 'circuit', 'process', 'method', 'function',
      'autotroph', 'heterotroph', 'ecosystem', 'habitat',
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
    'General': [
      'learn', 'study', 'understand', 'explain', 'help', 'teach',
      'what', 'why', 'how', 'when', 'where', 'which',
      'science', 'math', 'english', 'social', 'history', 'geography',
      'subject', 'topic', 'concept', 'lesson', 'homework',
    ],
  };
  
  /// STRICT local validation - checks inappropriate content FIRST
  static bool validateQuestionLocal(String question, String subject, String grade) {
    // Basic checks
    if (question.trim().isEmpty) return false;
    if (question.trim().length < 2) return false;

    final lowerQuestion = question.toLowerCase();
    
    // FIRST: Check for inappropriate content (STRICT)
    for (var keyword in INAPPROPRIATE_KEYWORDS) {
      if (lowerQuestion.contains(keyword)) {
        print('❌ BLOCKED: Question contains inappropriate keyword: $keyword');
        return false;
      }
    }
    
    // Check if question contains subject-related keywords
    final keywords = subjectKeywords[subject] ?? subjectKeywords['General'] ?? [];
    final questionWords = lowerQuestion.split(RegExp(r'\s+'));
    
    final questionIndicators = [
      'what', 'why', 'how', 'when', 'where', 'which', 'who',
      'explain', 'define', 'describe', 'tell', 'about', 'mean',
      'difference', 'between', 'compare', 'example', 'examples'
    ];
    
    final hasQuestionIndicator = questionIndicators.any((word) => lowerQuestion.contains(word));
    final hasSubjectKeyword = questionWords.any((word) => keywords.contains(word));
    final isShortSelection = questionWords.length <= 3;
    
    return hasQuestionIndicator || hasSubjectKeyword || isShortSelection;
  }
  
  /// Validates question using LLM
  static Future<ValidationResult> validateQuestionWithLLM({
    required String question,
    required String subject,
    required String grade,
    required String chapter,
  }) async {
    try {
      // FIRST: Check locally for inappropriate content
      final lowerQuestion = question.toLowerCase();
      for (var keyword in INAPPROPRIATE_KEYWORDS) {
        if (lowerQuestion.contains(keyword)) {
          return ValidationResult(
            isValid: false,
            reason: 'I\'m sorry, but I cannot provide information on that topic. If you have any questions related to your studies or any other academic subject, feel free to ask.',
          );
        }
      }
      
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
        print('⚠️ LLM API returned ${response.statusCode}, using local validation');
        return ValidationResult(
          isValid: validateQuestionLocal(question, subject, grade),
          reason: 'Please ask questions related to your studies',
        );
      }
    } catch (e) {
      print('⚠️ LLM Validation error, falling back to local: $e');
      return ValidationResult(
        isValid: validateQuestionLocal(question, subject, grade),
        reason: 'Please ask questions related to your studies',
      );
    }
  }
  
  /// Main validation method
  static Future<ValidationResult> validateQuestion({
    required String question,
    required String subject,
    required String grade,
    required String chapter,
  }) async {
    if (useLLMValidation) {
      return await validateQuestionWithLLM(
        question: question,
        subject: subject,
        grade: grade,
        chapter: chapter,
      );
    } else {
      final isValid = validateQuestionLocal(question, subject, grade);
      return ValidationResult(
        isValid: isValid,
        reason: isValid 
            ? 'Question looks relevant'
            : 'I\'m sorry, but I cannot provide information on that topic. If you have any questions related to your studies or any other academic subject, feel free to ask.',
      );
    }
  }
  
  /// Ask question and get AI response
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

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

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
}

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
}
