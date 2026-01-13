// lib/models/elevenlabs_session_model.dart
// Model for ElevenLabs session with conversation token

class ElevenLabsSessionModel {
  final String conversationId;
  final String conversationToken;  // Changed from signedUrl
  final String status;
  final String provider;
  final Map<String, dynamic>? chapterInfo;

  ElevenLabsSessionModel({
    required this.conversationId,
    required this.conversationToken,
    required this.status,
    required this.provider,
    this.chapterInfo,
  });

  factory ElevenLabsSessionModel.fromJson(Map<String, dynamic> json) {
    return ElevenLabsSessionModel(
      conversationId: json['conversation_id'] as String,
      conversationToken: json['conversation_token'] as String,  // Changed
      status: json['status'] as String,
      provider: json['provider'] as String,
      chapterInfo: json['chapter_info'] as Map<String, dynamic>?,
    );
  }
}
