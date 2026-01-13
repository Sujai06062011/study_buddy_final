// lib/services/elevenlabs_audio_service.dart
// Updated to use conversation_token instead of signed_url

import 'package:cloud_functions/cloud_functions.dart';

class ElevenLabsAudioService {
  static final _functions = FirebaseFunctions.instance;

  // Updated model class
  static Future<ElevenLabsSession> createSession({
    required int grade,
    required String subject,
    required int chapterNumber,
    required String chapterTitle,
    required String studentName,
  }) async {
    try {
      print('🎙️ ElevenLabs Mode: FIREBASE');
      
      final callable = _functions.httpsCallable('create_elevenlabs_session');
      
      final data = {
        'grade': grade,
        'subject': subject,
        'chapter_number': chapterNumber,
        'chapter_title': chapterTitle,
        'student_name': studentName,
      };
      
      print('📡 Creating session at: ${callable.toString()}');
      print('📦 Request: $data');
      
      final result = await callable.call(data);
      
      print('📊 Response Status: 200');
      print('📄 Response Body: ${result.data}');
      
      return ElevenLabsSession.fromJson(result.data);
      
    } catch (e) {
      print('❌ Error creating session: $e');
      rethrow;
    }
  }

  static Future<void> endSession({
    required String conversationId,
    required int durationSeconds,
  }) async {
    try {
      print('🛑 Ending session: $conversationId');
      
      final callable = _functions.httpsCallable('end_elevenlabs_session');
      
      final result = await callable.call({
        'conversation_id': conversationId,
        'duration_seconds': durationSeconds,
      });
      
      print('📊 End Status: ${result.data['status']}');
      
      if (result.data['estimated_cost'] != null) {
        print('💰 Estimated cost: \$${result.data['estimated_cost']}');
      }
      
    } catch (e) {
      print('❌ Error ending session: $e');
    }
  }

  static Future<Map<String, dynamic>> getUsage() async {
    try {
      final callable = _functions.httpsCallable('get_elevenlabs_usage');
      final result = await callable.call();
      return result.data;
    } catch (e) {
      print('❌ Error getting usage: $e');
      rethrow;
    }
  }
}

// Updated model class
class ElevenLabsSession {
  final String conversationId;
  final String conversationToken;  // Changed from signedUrl
  final String status;
  final String provider;
  final Map<String, dynamic>? chapterInfo;

  ElevenLabsSession({
    required this.conversationId,
    required this.conversationToken,
    required this.status,
    required this.provider,
    this.chapterInfo,
  });

  factory ElevenLabsSession.fromJson(Map<String, dynamic> json) {
    return ElevenLabsSession(
      conversationId: json['conversation_id'] as String,
      conversationToken: json['conversation_token'] as String,
      status: json['status'] as String,
      provider: json['provider'] as String,
      chapterInfo: json['chapter_info'] != null 
          ? Map<String, dynamic>.from(json['chapter_info'] as Map)
          : null,
    );
  }
}
