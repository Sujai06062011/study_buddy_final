// FILE: lib/screens/ai_learning_screen.dart
// UPDATED: Added LLM integration with validation and speech-to-text

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/chapter_content_service.dart';
import '../services/ai_chat_service.dart';
import '../services/speech_to_text_service.dart';

class AILearningScreen extends StatefulWidget {
  final String subject;
  final int chapterNumber;
  final String chapterTitle;

  const AILearningScreen({
    Key? key,
    required this.subject,
    required this.chapterNumber,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  State<AILearningScreen> createState() => _AILearningScreenState();
}

class _AILearningScreenState extends State<AILearningScreen> {
  final TextEditingController _questionController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  final SpeechToTextService _speechService = SpeechToTextService();
  
  bool _isListening = false;
  bool _isLoadingResponse = false; // NEW: Loading state for LLM
  Set<String> _selectedTopics = {};
  
  // Dynamic loading
  List<Map<String, dynamic>> _dynamicChips = [];
  bool _isLoading = true;
  bool _hasContent = false;
  int _userGrade = 7;
  String _conversationContext = ''; // NEW: Track conversation history

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _loadChips();
    _loadInitialQuestion();
  }

  /// Load initial question from SharedPreferences
  Future<void> _loadInitialQuestion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final question = prefs.getString('ai_question');
      
      if (question != null && question.isNotEmpty) {
        setState(() {
          _questionController.text = question;
        });
        await prefs.remove('ai_question');
      }
    } catch (e) {
      print('Error loading initial question: $e');
    }
  }

  Future<void> _loadChips() async {
    final grade = AuthService.getCurrentUserGrade() ?? 7;
    setState(() => _userGrade = grade);

    final chips = await ChapterContentService.getAIModeChips(
      grade: _userGrade,
      subject: widget.subject,
      chapterNumber: widget.chapterNumber,
    );

    if (mounted) {
      setState(() {
        if (chips != null && chips.isNotEmpty) {
          _dynamicChips = chips;
          _hasContent = true;
        } else {
          _dynamicChips = [];
          _hasContent = false;
        }
        _isLoading = false;
      });

      // Add initial greeting
      _messages.add(ChatMessage(
        text: "Hi! I'm Li, your AI learning companion. Ask me anything about this chapter, and I'll help you understand it better! 🌟",
        isUser: false,
        timestamp: DateTime.now(),
      ));
    }
  }

List<Map<String, dynamic>> get _topicChips {
  return _dynamicChips.map((chip) {
    // Extract explanation paragraphs and combine them
    String staticExplanation = '';
    if (chip['explanation'] != null) {
      final explanation = chip['explanation'];
      if (explanation['paragraphs'] != null) {
        final paragraphs = explanation['paragraphs'] as List;
        staticExplanation = paragraphs.join('\n\n');  // Combine all paragraphs
      }
    }
    
    return {
      'id': chip['id'] as String? ?? '',
      'text': _makeChipTitleCrisp(chip['title'] as String? ?? 'Topic'),
      'static_explanation': staticExplanation,  // Combined paragraphs from JSON
      'ai_enabled': chip['ai_enabled'] ?? true,
      'color': _getChipColor(_dynamicChips.indexOf(chip)),
    };
  }).toList();
}

  String _makeChipTitleCrisp(String title) {
    String crisp = title.trim();
    crisp = crisp.replaceAll(RegExp(r'^\d+\.\s*'), '');
    crisp = crisp.replaceAll('"', '');
    
    if (crisp.length > 50) {
      if (crisp.contains(':')) {
        crisp = crisp.split(':').last.trim();
      } else if (crisp.contains('—')) {
        crisp = crisp.split('—').first.trim();
      } else if (crisp.contains('–')) {
        crisp = crisp.split('–').first.trim();
      }
      
      if (crisp.length > 50) {
        final words = crisp.split(' ');
        crisp = '';
        for (var word in words) {
          if ((crisp + ' ' + word).length > 45) break;
          crisp += (crisp.isEmpty ? '' : ' ') + word;
        }
      }
    }
    
    return crisp;
  }

  Color _getChipColor(int index) {
    final colors = [
      const Color(0xFFE8F0FF),
      const Color(0xFFFDEFFF),
      const Color(0xFFE3FFF3),
      const Color(0xFFFFF4E8),
      const Color(0xFFFFE8F0),
    ];
    return colors[index % colors.length];
  }

  Future<void> _initSpeech() async {
    await _speechService.initialize();
  }

  void _handleChipTap(Map<String, dynamic> chipData) {
    final chipText = chipData['text'] as String;
    final staticExplanation = chipData['static_explanation'] as String;
    
    setState(() {
      bool wasSelected = _selectedTopics.contains(chipText);
      
      if (wasSelected) {
        _selectedTopics.remove(chipText);
      } else {
        _selectedTopics.add(chipText);
        
        _messages.add(ChatMessage(
          text: chipText,
          isUser: true,
          timestamp: DateTime.now(),
        ));
        
        _scrollToBottom();
        
        Future.delayed(const Duration(milliseconds: 500), () {
          setState(() {
            _messages.add(ChatMessage(
              text: staticExplanation,
              isUser: false,
              timestamp: DateTime.now(),
            ));
          });
          _scrollToBottom();
        });
      }
    });
  }

  // NEW: Handle question with LLM validation and response
  Future<void> _handleSendQuestion(String question) async {
    if (question.trim().isEmpty) return;
    
    // Add user message
    setState(() {
      _messages.add(ChatMessage(
        text: question,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoadingResponse = true;
    });

    _scrollToBottom();

    try {
      // Step 1: Validate question
      final validation = await AIChatService.validateQuestion(
        question: question,
        subject: widget.subject,
        grade: 'Grade $_userGrade',
        chapter: widget.chapterTitle,
      );

      if (!validation.isValid) {
        // Show validation error
        setState(() {
          _messages.add(ChatMessage(
            text: "⚠️ ${validation.reason}\n\nPlease ask a question related to ${widget.subject} for Grade $_userGrade.",
            isUser: false,
            timestamp: DateTime.now(),
            isError: true,
          ));
          _isLoadingResponse = false;
        });
        _scrollToBottom();
        return;
      }

      // Step 2: Get LLM response
      final response = await AIChatService.askQuestion(
        question: question,
        grade: 'Grade $_userGrade',
        subject: widget.subject,
        chapter: 'Chapter ${widget.chapterNumber}',
        chapterName: widget.chapterTitle,
        previousContext: _conversationContext,
      );

      // Update conversation context
      _conversationContext += "\nQ: $question\nA: ${response.answer}";

      // Add AI response
      setState(() {
        _messages.add(ChatMessage(
          text: response.answer,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoadingResponse = false;
      });

    } catch (e) {
      print('Error getting AI response: $e');
      
      // Show error message
      setState(() {
        _messages.add(ChatMessage(
          text: "Sorry, I'm having trouble connecting right now. Please try again in a moment. 🔄",
          isUser: false,
          timestamp: DateTime.now(),
          isError: true,
        ));
        _isLoadingResponse = false;
      });
    }

    _scrollToBottom();
  }

  void _handleSendMessage() {
    if (_questionController.text.trim().isEmpty) return;

    final question = _questionController.text.trim();
    _handleSendQuestion(question);
    _questionController.clear();
  }

  // NEW: Handle speech with transcription and edit
  Future<void> _handleMicClick() async {
    if (_isListening) {
      // Stop listening
      await _speechService.stopListening();
      setState(() => _isListening = false);
    } else {
      // Start listening
      try {
        setState(() => _isListening = true);
        
        await _speechService.startListening(
          onResult: (transcript) {
            // Final result - show in text field for editing
            setState(() {
              _questionController.text = transcript;
              _isListening = false;
            });
          },
          onPartialResult: (transcript) {
            // Partial result - update text field in real-time
            setState(() {
              _questionController.text = transcript;
            });
          },
        );
      } catch (e) {
        print('Speech recognition error: $e');
        setState(() => _isListening = false);
        
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Speech recognition not available. Please type your question.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String? _getBreadcrumb() {
    return 'Chapter ${widget.chapterNumber} → ${widget.chapterTitle}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFE5E7F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFE5E7F5),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'AI Learning Mode',
            style: TextStyle(color: Colors.black),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFE5E7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE5E7F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7F5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Learning Mode',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ask anything and learn deeper!',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                if (_getBreadcrumb() != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getBreadcrumb()!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4E7FFF),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Topics chips
          if (_topicChips.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              color: Colors.white,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _topicChips.map((chip) {
                  final isSelected = _selectedTopics.contains(chip['text']);
                  return GestureDetector(
                    onTap: () => _handleChipTap(chip),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? const Color(0xFF4E7FFF)
                            : chip['color'] as Color,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected 
                              ? const Color(0xFF4E7FFF)
                              : (chip['color'] as Color).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        chip['text'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected ? Colors.white : const Color(0xFF4E7FFF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          // Chat messages
          Expanded(
            child: Container(
              color: const Color(0xFFE5E7F5),
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isLoadingResponse ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length && _isLoadingResponse) {
                    return _buildLoadingIndicator();
                  }
                  return _buildMessageBubble(_messages[index]);
                },
              ),
            ),
          ),

          // Input area with submit button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _questionController,
                              decoration: const InputDecoration(
                                hintText: 'Ask a question about this chapter...',
                                hintStyle: TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _handleSendMessage(),
                              enabled: !_isLoadingResponse,
                            ),
                          ),
                          // NEW: Submit button
                          if (_questionController.text.isNotEmpty || _isListening)
                            IconButton(
                              icon: const Icon(Icons.send),
                              onPressed: _isLoadingResponse ? null : _handleSendMessage,
                              color: const Color(0xFF4E7FFF),
                              iconSize: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Mic button
                  GestureDetector(
                    onTap: _isLoadingResponse ? null : _handleMicClick,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _isListening 
                            ? const Color(0xFFEF4444)
                            : _isLoadingResponse
                                ? const Color(0xFF9CA3AF)
                                : const Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isListening ? Icons.mic_off : Icons.mic,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Loading indicator for AI response
  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4E7FFF)),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Thinking...',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: message.isError
                ? const Color(0xFFFEE2E2)
                : message.isUser 
                    ? const Color(0xFF4E7FFF)
                    : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  fontSize: 14,
                  color: message.isError
                      ? const Color(0xFF991B1B)
                      : message.isUser 
                          ? Colors.white 
                          : const Color(0xFF1F1F1F),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatTime(message.timestamp),
                style: TextStyle(
                  fontSize: 11,
                  color: message.isError
                      ? const Color(0xFF991B1B).withOpacity(0.7)
                      : message.isUser 
                          ? Colors.white.withOpacity(0.7)
                          : const Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void dispose() {
    _questionController.dispose();
    _scrollController.dispose();
    _speechService.cancel();
    super.dispose();
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError; // NEW: Flag for error messages

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
  });
}
