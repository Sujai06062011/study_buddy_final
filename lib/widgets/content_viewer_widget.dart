// FILE: lib/widgets/content_viewer_widget.dart
// FIXED: Uses JsonContentRenderer for original beautiful UI + adds highlighting

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:convert';
import '../screens/ai_learning_screen.dart';
import 'json_content_renderer.dart';

class ContentViewerWidget extends StatefulWidget {
  final String content;
  final String sectionType;
  final String subject;
  final int chapterNumber;
  final String chapterTitle;
  final Function(bool)? onMiniPlayerStateChanged; // NEW: Callback

  const ContentViewerWidget({
    Key? key,
    required this.content,
    required this.sectionType,
    required this.subject,
    required this.chapterNumber,
    required this.chapterTitle,
    this.onMiniPlayerStateChanged, // NEW: Optional callback
  }) : super(key: key);

  @override
  State<ContentViewerWidget> createState() => ContentViewerWidgetState();
}

class ContentViewerWidgetState extends State<ContentViewerWidget>
    with TickerProviderStateMixin {
  final FlutterTts _flutterTts = FlutterTts();
  final ScrollController _scrollController = ScrollController();
  
  bool _isReading = false;
  bool _showSelectionMenu = false;
  String _selectedText = '';
  bool _showMiniPlayer = false;
  bool _isPaused = false;
  
  List<String> _sentences = [];
  int _currentSentenceIndex = 0;
  int _resumeFromIndex = 0;
  String _fullPlainText = '';
  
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
    _extractSectionsAndText(widget.content);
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

  void _extractSectionsAndText(String jsonContent) {
    try {
      final data = json.decode(jsonContent);
      final buffer = StringBuffer();
      _sections.clear();
      
      final type = data['type'];
      final itemsData = data['data'] as List;
      
      for (int i = 0; i < itemsData.length; i++) {
        final item = itemsData[i];
        final sectionBuffer = StringBuffer();
        
        // Extract heading
        String heading = '';
        if (item['heading'] != null) heading = item['heading'];
        else if (item['title'] != null) heading = item['title'];
        else if (item['concept'] != null) heading = item['concept'];
        else if (item['term'] != null) heading = item['term'];
        else if (item['field'] != null) heading = item['field'];
        
        sectionBuffer.write('$heading. ');
        
        // Extract content
        if (item['paragraphs'] != null) {
          for (var para in item['paragraphs']) {
            sectionBuffer.write('$para ');
          }
        } else if (item['explanation'] != null) {
          sectionBuffer.write('${item['explanation']} ');
        } else if (item['definition'] != null) {
          sectionBuffer.write('${item['definition']} ');
        } else if (item['content'] != null) {
          sectionBuffer.write('${item['content']} ');
        } else if (item['application'] != null) {
          sectionBuffer.write('${item['application']} ');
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
        
        _sectionKeys[i] = GlobalKey();
      }
      
      _fullPlainText = buffer.toString().trim();
    } catch (e) {
      _fullPlainText = jsonContent;
    }
  }

  List<String> _splitIntoSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
  }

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
      // Notify parent
      widget.onMiniPlayerStateChanged?.call(true);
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

  Future<void> _startReadAloud() async {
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
      // Notify parent
      widget.onMiniPlayerStateChanged?.call(true);
    }

    _miniPlayerController.forward();
    _scrollToSection(0);
    await _readNextSentence();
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
      // Notify parent
      widget.onMiniPlayerStateChanged?.call(false);
    }

    _miniPlayerController.reverse();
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
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          child: Column(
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
    );
  }

  Widget _buildContentWithHighlight() {
    try {
      final data = json.decode(widget.content);
      final type = data['type'];
      final itemsData = data['data'] as List;
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: itemsData.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isCurrentSection = _showMiniPlayer && index == _currentSectionIndex;
          
          return Container(
            key: _sectionKeys[index],
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrentSection 
                    ? const Color(0xFF4E7FFF)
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
              child: _buildSingleItemWithRenderer(item, type),
            ),
          );
        }).toList(),
      );
    } catch (e) {
      // Fallback: use JsonContentRenderer for entire content
      return JsonContentRenderer(
        jsonContent: widget.content,
        sectionType: widget.sectionType,
      );
    }
  }

  // NEW: Render single item using JsonContentRenderer approach
  Widget _buildSingleItemWithRenderer(Map<String, dynamic> item, String type) {
    // Create a mini JSON structure for this single item
    final singleItemJson = json.encode({
      'type': type,
      'data': [item], // Wrap single item in array
    });
    
    return JsonContentRenderer(
      jsonContent: singleItemJson,
      sectionType: widget.sectionType,
    );
  }

  Widget _buildSelectionMenu() {
    return Positioned(
      top: 20,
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

  bool get isReading => _isReading;
  bool get showMiniPlayer => _showMiniPlayer;
  
  // Public methods to control from parent screens
  Future<void> startReadAloud() async {
    await _startReadAloud();
  }
  
  Future<void> stopReadAloud() async {
    await _stopReading();
  }
}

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
