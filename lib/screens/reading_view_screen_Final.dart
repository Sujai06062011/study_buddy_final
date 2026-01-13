// SOLUTION: Section-level highlighting that works with JSON UI
// Strategy: Instead of word/sentence highlighting, highlight the entire section being read

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:convert';
import '../services/achievement_service.dart';
import '../services/chapter_progress_service.dart';
import '../services/chapter_content_service.dart';
import '../services/auth_service.dart';
import '../widgets/json_content_renderer.dart';
import 'ai_learning_screen.dart';

class ReadingViewScreen extends StatefulWidget {
  final String subject;
  final int chapterNumber;
  final String chapterTitle;

  const ReadingViewScreen({
    Key? key,
    required this.subject,
    required this.chapterNumber,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  State<ReadingViewScreen> createState() => _ReadingViewScreenState();
}

class _ReadingViewScreenState extends State<ReadingViewScreen>
    with TickerProviderStateMixin {
  final FlutterTts _flutterTts = FlutterTts();
  final AchievementService _achievementService = AchievementService();
  final ChapterProgressService _progressService = ChapterProgressService();
  final ScrollController _scrollController = ScrollController();
  
  bool _isReading = false;
  bool _isCompleted = false;
  bool _isLoading = true;
  String _content = '';
  int _userGrade = 7;
  bool _hasContent = false;
  
  bool _showSelectionMenu = false;
  String _selectedText = '';
  
  bool _showMiniPlayer = false;
  bool _isPaused = false;
  
  List<String> _sentences = [];
  int _currentSentenceIndex = 0;
  int _resumeFromIndex = 0;
  String _fullPlainText = '';
  
  // NEW: Section tracking for highlighting
  List<SectionData> _sections = [];
  int _currentSectionIndex = 0;
  final Map<int, GlobalKey> _sectionKeys = {};
  
  late AnimationController _miniPlayerController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initialize();
  }

  void _initializeAnimations() {
    _miniPlayerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _miniPlayerController,
      curve: Curves.easeOutBack,
    ));
  }

  Future<void> _initialize() async {
    await _initializeTTS();
    
    final grade = AuthService.getCurrentUserGrade() ?? 7;
    if (mounted) {
      setState(() => _userGrade = grade);
    }
    
    await _loadContent();
    await _loadCompletionStatus();
  }

  Future<void> _initializeTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setCompletionHandler(() {
      if (!mounted) return;
      
      if (_currentSentenceIndex < _sentences.length - 1) {
        _readNextSentence();
      } else {
        _stopReading();
      }
    });
  }

  Future<void> _loadContent() async {
    final content = await ChapterContentService.getSectionContent(
      grade: _userGrade,
      subject: widget.subject,
      chapterNumber: widget.chapterNumber,
      sectionKey: 'read_mode',
    );

    if (mounted) {
      setState(() {
        if (content != null && content.isNotEmpty) {
          _content = content;
          _extractSectionsAndText(content);
          _hasContent = true;
        } else {
          _content = 'Content not available for this chapter.';
          _hasContent = false;
        }
        _isLoading = false;
      });
    }
  }

  // NEW: Extract sections for highlighting
  void _extractSectionsAndText(String jsonContent) {
    try {
      final data = json.decode(jsonContent);
      final buffer = StringBuffer();
      _sections.clear();
      
      if (data['type'] == 'array_of_sections') {
        final sectionsData = data['data'] as List;
        
        for (int i = 0; i < sectionsData.length; i++) {
          final section = sectionsData[i];
          final heading = section['heading'] as String;
          final paragraphs = section['paragraphs'] as List?;
          
          // Build text for this section
          final sectionBuffer = StringBuffer();
          sectionBuffer.write('$heading. ');
          
          if (paragraphs != null) {
            for (var para in paragraphs) {
              sectionBuffer.write('$para ');
            }
          }
          
          final sectionText = sectionBuffer.toString();
          final startIndex = buffer.length;
          buffer.write(sectionText);
          final endIndex = buffer.length;
          
          _sections.add(SectionData(
            index: i,
            heading: heading,
            text: sectionText,
            startCharIndex: startIndex,
            endCharIndex: endIndex,
          ));
          
          // Create key for scrolling
          _sectionKeys[i] = GlobalKey();
        }
      }
      
      _fullPlainText = buffer.toString().trim();
    } catch (e) {
      _fullPlainText = jsonContent;
    }
  }

  Future<void> _loadCompletionStatus() async {
    final isComplete = await _progressService.isSectionComplete(
      widget.subject,
      widget.chapterNumber,
      'read_mode',
    );
    if (mounted) {
      setState(() => _isCompleted = isComplete);
    }
  }

  List<String> _splitIntoSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
  }

  // NEW: Determine which section a sentence belongs to
  int _getSectionForSentenceIndex(int sentenceIndex) {
    int charPosition = 0;
    for (int i = 0; i <= sentenceIndex && i < _sentences.length; i++) {
      if (i == sentenceIndex) break;
      charPosition += _sentences[i].length + 1;
    }
    
    for (int i = 0; i < _sections.length; i++) {
      if (charPosition >= _sections[i].startCharIndex && 
          charPosition < _sections[i].endCharIndex) {
        return i;
      }
    }
    
    return 0;
  }

  // NEW: Auto-scroll to section
  void _scrollToSection(int sectionIndex) {
    if (_sectionKeys.containsKey(sectionIndex) && 
        _sectionKeys[sectionIndex]!.currentContext != null) {
      Future.delayed(const Duration(milliseconds: 100), () {
        Scrollable.ensureVisible(
          _sectionKeys[sectionIndex]!.currentContext!,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.2,
        );
      });
    }
  }

  Future<void> _speakSelection() async {
    if (mounted) {
      setState(() => _showSelectionMenu = false);
    }
    await _flutterTts.speak(_selectedText);
  }

  Future<void> _askAIAboutSelection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ai_question', _selectedText);
    
    if (mounted) {
      setState(() => _showSelectionMenu = false);
    }

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AILearningScreen(
            subject: widget.subject,
            chapterNumber: widget.chapterNumber,
            chapterTitle: widget.chapterTitle,
          ),
        ),
      );
    }
  }

  Future<void> _listenFromSelection() async {
    if (mounted) {
      setState(() => _showSelectionMenu = false);
    }

    _sentences = _splitIntoSentences(_fullPlainText);

    int startSentence = 0;
    for (int i = 0; i < _sentences.length; i++) {
      if (_sentences[i].contains(_selectedText)) {
        startSentence = i;
        break;
      }
    }

    final startSection = _getSectionForSentenceIndex(startSentence);

    if (mounted) {
      setState(() {
        _currentSentenceIndex = startSentence;
        _resumeFromIndex = startSentence;
        _currentSectionIndex = startSection;
        _showMiniPlayer = true;
        _isPaused = false;
        _isReading = true;
      });
    }

    _miniPlayerController.forward();
    _scrollToSection(startSection);
    await Future.delayed(const Duration(milliseconds: 100));
    await _readNextSentence();
  }

  Future<void> _readNextSentence() async {
    if (!mounted) return;
    
    if (_currentSentenceIndex >= _sentences.length) {
      await _stopReading();
      return;
    }

    // Update current section
    final newSection = _getSectionForSentenceIndex(_currentSentenceIndex);
    if (newSection != _currentSectionIndex) {
      if (mounted) {
        setState(() => _currentSectionIndex = newSection);
      }
      _scrollToSection(newSection);
    }

    await _flutterTts.speak(_sentences[_currentSentenceIndex]);
    
    if (mounted) {
      setState(() {
        _currentSentenceIndex++;
      });
    }
  }

  Future<void> _toggleReadAloud() async {
    if (_isReading) {
      await _stopReading();
    } else {
      _sentences = _splitIntoSentences(_fullPlainText);

      if (mounted) {
        setState(() {
          _currentSentenceIndex = 0;
          _resumeFromIndex = 0;
          _currentSectionIndex = 0;
          _showMiniPlayer = true;
          _isPaused = false;
          _isReading = true;
        });
      }

      _miniPlayerController.forward();
      _scrollToSection(0);
      await _readNextSentence();
    }
  }

  Future<void> _pauseReading() async {
    await _flutterTts.pause();
    if (mounted) {
      setState(() {
        _isPaused = true;
        _resumeFromIndex = _currentSentenceIndex - 1;
      });
    }
  }

  Future<void> _resumeReading() async {
    if (mounted) {
      setState(() {
        _isPaused = false;
        _currentSentenceIndex = _resumeFromIndex;
      });
    }
    await _readNextSentence();
  }

  Future<void> _togglePause() async {
    if (_isPaused) {
      await _resumeReading();
    } else {
      await _pauseReading();
    }
  }

  Future<void> _stopReading() async {
    await _flutterTts.stop();
    
    if (mounted) {
      setState(() {
        _isReading = false;
        _isPaused = false;
        _showMiniPlayer = false;
        _currentSentenceIndex = 0;
        _resumeFromIndex = 0;
        _currentSectionIndex = 0;
        _sentences = [];
      });
    }

    _miniPlayerController.reverse();
  }

  Future<void> _markComplete() async {
    if (mounted) {
      setState(() => _isCompleted = true);
    }
    
    if (_isReading) {
      await _stopReading();
    }

    await _progressService.markSectionComplete(
      widget.subject,
      widget.chapterNumber,
      'read_mode',
    );

    if (mounted) {
      await _achievementService.awardPoints(
        5,
        context,
        message: 'Chapter Complete! 📚',
      );
      
      await _achievementService.trackChapterCompletion(
        widget.subject,
        context,
      );
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _miniPlayerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () async {
            await _stopReading();
            if (mounted) Navigator.pop(context);
          },
        ),
        title: Text(
          widget.chapterTitle,
          style: const TextStyle(color: Colors.black),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectionArea(
                        contextMenuBuilder: (context, selectableRegionState) {
                          return const SizedBox.shrink();
                        },
                        onSelectionChanged: (selection) {
                          final selectedText = selection?.plainText ?? '';
                          if (mounted) {
                            setState(() {
                              _selectedText = selectedText.trim();
                              _showSelectionMenu = _selectedText.isNotEmpty && !_showMiniPlayer;
                            });
                          }
                        },
                        child: _buildContentWithHighlight(),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),

                if (_showSelectionMenu) _buildSelectionMenu(),

                if (!_showMiniPlayer)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isCompleted ? null : _markComplete,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isCompleted
                                    ? Colors.grey
                                    : const Color(0xFF10B981),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isCompleted ? Icons.check_circle : Icons.check,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isCompleted ? 'Completed' : 'Mark Complete',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _toggleReadAloud,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                side: const BorderSide(
                                  color: Color(0xFF4E7FFF),
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.volume_up,
                                    size: 20,
                                    color: Color(0xFF4E7FFF),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Read Aloud',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF4E7FFF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (_showMiniPlayer)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: _buildMiniPlayer(),
                    ),
                  ),
              ],
            ),
    );
  }

  // NEW: Build content with section highlighting
  Widget _buildContentWithHighlight() {
    try {
      final data = json.decode(_content);
      
      if (data['type'] == 'array_of_sections') {
        final sectionsData = data['data'] as List;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: sectionsData.asMap().entries.map((entry) {
            final index = entry.key;
            final section = entry.value;
            final isCurrentSection = _showMiniPlayer && index == _currentSectionIndex;
            
            return Container(
              key: _sectionKeys[index],
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isCurrentSection 
                      ? const Color(0xFF4E7FFF)  // Blue border when reading
                      : Colors.transparent,
                  width: 3,
                ),
                boxShadow: isCurrentSection
                    ? [
                        BoxShadow(
                          color: const Color(0xFF4E7FFF).withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: _buildSectionContent(section),
              ),
            );
          }).toList(),
        );
      }
      
      return JsonContentRenderer(
        jsonContent: _content,
        sectionType: 'read_mode',
      );
    } catch (e) {
      return JsonContentRenderer(
        jsonContent: _content,
        sectionType: 'read_mode',
      );
    }
  }

  // Build individual section content
  Widget _buildSectionContent(Map<String, dynamic> section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section['heading'] ?? '',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4E7FFF),
          ),
        ),
        const SizedBox(height: 16),
        
        if (section['paragraphs'] != null)
          ...(section['paragraphs'] as List).map((para) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                para,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF374151),
                  height: 1.6,
                ),
              ),
            );
          }).toList(),
        
        const SizedBox(height: 16),
        
        if (section['key_points'] != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF4E7FFF), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.lightbulb, color: Color(0xFF4E7FFF), size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Key Points',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...(section['key_points'] as List).map((point) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 20, color: Color(0xFF4E7FFF))),
                        Expanded(
                          child: Text(
                            point,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF374151),
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        
        const SizedBox(height: 16),
        
        if (section['example'] != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.emoji_objects, color: Color(0xFFF59E0B), size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Example',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  section['example'],
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF374151),
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSelectionMenu() {
    return Positioned(
      top: 100,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildMenuButton(
              icon: Icons.volume_up,
              label: 'Read this',
              color: const Color(0xFF4E7FFF),
              onTap: _speakSelection,
            ),
            const VerticalDivider(width: 1),
            _buildMenuButton(
              icon: Icons.chat_bubble_outline,
              label: 'Ask Li',
              color: const Color(0xFF10B981),
              onTap: _askAIAboutSelection,
            ),
            const VerticalDivider(width: 1),
            _buildMenuButton(
              icon: Icons.headphones,
              label: 'Read from Here',
              color: const Color(0xFFFF8C00),
              onTap: _listenFromSelection,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniPlayer() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.headphones, color: Color(0xFF4E7FFF), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isPaused ? 'Paused' : 'Reading...',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isPaused 
                          ? 'Resume from sentence ${_resumeFromIndex + 1}'
                          : _sections.isNotEmpty
                              ? 'Section: ${_sections[_currentSectionIndex].heading}'
                              : 'Sentence ${_currentSentenceIndex} of ${_sentences.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _togglePause,
                icon: Icon(
                  _isPaused ? Icons.play_arrow : Icons.pause,
                  size: 20,
                ),
                label: Text(_isPaused ? 'Resume' : 'Pause'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4E7FFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _stopReading,
                icon: const Icon(Icons.stop, size: 20),
                label: const Text('Stop'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Helper class to track section data
class SectionData {
  final int index;
  final String heading;
  final String text;
  final int startCharIndex;
  final int endCharIndex;

  SectionData({
    required this.index,
    required this.heading,
    required this.text,
    required this.startCharIndex,
    required this.endCharIndex,
  });
}
