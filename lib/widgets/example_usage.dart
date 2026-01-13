import 'package:flutter/material.dart';
import 'content_display_widgets.dart';
import 'enhanced_content_widgets.dart';

/// Example usage of the content display system
class ChapterViewScreen extends StatefulWidget {
  const ChapterViewScreen({Key? key}) : super(key: key);

  @override
  State<ChapterViewScreen> createState() => _ChapterViewScreenState();
}

class _ChapterViewScreenState extends State<ChapterViewScreen> {
  // Example data - replace with your actual data
  final String chapterTitle = "Nutrition in Plants";
  final String contentType = "simple_overview"; // or 'read_mode', 'must_know', etc.
  
  // Sample content - this would come from your backend
  final String sampleContent = """
**What is Nutrition?**
Nutrition means taking in food and using it for growth, repair, and energy. All living things need food to live.

**How Do Plants Get Food?**
Plants make their own food using water, carbon dioxide, and minerals from the environment. This is called autotrophic nutrition. Plants are called autotrophs.

**How Do Animals Get Food?**
Animals cannot make their own food. They eat plants or other animals for food.
""";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Chapter View'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: ChapterContentDisplay(
        contentType: contentType,
        content: sampleContent,
        chapterTitle: chapterTitle,
      ),
    );
  }
}

/// Advanced example with custom layout and animations
class AdvancedChapterView extends StatefulWidget {
  final Map<String, dynamic> chapterData;

  const AdvancedChapterView({
    Key? key,
    required this.chapterData,
  }) : super(key: key);

  @override
  State<AdvancedChapterView> createState() => _AdvancedChapterViewState();
}

class _AdvancedChapterViewState extends State<AdvancedChapterView> {
  String selectedTab = 'overview';
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // Custom app bar with gradient
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.indigo.shade600,
                      Colors.purple.shade600,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text(
                          'Chapter 1',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.chapterData['title'] ?? 'Chapter Title',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ChapterProgressIndicator(
                          progress: 0.65,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Tab selector
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    _buildTabChip('Overview', 'overview', Icons.summarize),
                    _buildTabChip('Read', 'read_mode', Icons.menu_book),
                    _buildTabChip('Must Know', 'must_know', Icons.star),
                    _buildTabChip('Insights', 'industry_insights', Icons.business_center),
                    _buildTabChip('Prerequisites', 'pre_requisite', Icons.school),
                  ],
                ),
              ),
            ),
          ),
          
          // Content area
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildContentForTab(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Mark as complete or save progress
        },
        icon: const Icon(Icons.check),
        label: const Text('Mark Complete'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _buildTabChip(String label, String value, IconData icon) {
    final isSelected = selectedTab == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [Colors.indigo.shade600, Colors.purple.shade600],
                  )
                : null,
            color: isSelected ? null : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.indigo.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentForTab() {
    final content = widget.chapterData[selectedTab] ?? '';
    final title = widget.chapterData['title'] ?? '';

    return ChapterContentDisplay(
      contentType: selectedTab,
      content: content,
      chapterTitle: title,
    );
  }
}

/// Example showing how to use individual enhanced widgets
class CustomContentExample extends StatelessWidget {
  const CustomContentExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Custom Content Layout'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Animated header
            AnimatedContentCard(
              delay: 0,
              child: GradientHeaderWidget(
                title: 'Photosynthesis',
                subtitle: 'How plants make their food',
                icon: Icons.eco,
                gradientColors: [Colors.green.shade600, Colors.teal.shade600],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Expandable sections
            AnimatedContentCard(
              delay: 100,
              child: ExpandableContentSection(
                title: 'Key Concepts',
                icon: Icons.lightbulb,
                color: Colors.amber,
                children: [
                  HighlightedTextCard(
                    text: 'Plants are autotrophs - they make their own food',
                    highlightColor: Colors.amber,
                    icon: Icons.check_circle,
                  ),
                  HighlightedTextCard(
                    text: 'Photosynthesis occurs in leaves using chlorophyll',
                    highlightColor: Colors.amber,
                    icon: Icons.check_circle,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Numbered steps
            AnimatedContentCard(
              delay: 200,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Process of Photosynthesis',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TimelineStep(
                    title: 'Step 1: Absorption',
                    description: 'Plants absorb water from roots and CO2 from air',
                    color: Colors.blue,
                  ),
                  TimelineStep(
                    title: 'Step 2: Light Capture',
                    description: 'Chlorophyll in leaves captures sunlight energy',
                    color: Colors.green,
                  ),
                  TimelineStep(
                    title: 'Step 3: Food Production',
                    description: 'Energy converts CO2 and water into glucose',
                    isLast: true,
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Flip cards for definitions
            AnimatedContentCard(
              delay: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Key Terms',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FlipDefinitionCard(
                    term: 'Chlorophyll',
                    definition: 'The green pigment in plants that absorbs light energy for photosynthesis',
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  FlipDefinitionCard(
                    term: 'Stomata',
                    definition: 'Tiny pores on leaves that allow gas exchange (CO2 in, O2 out)',
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Topic chips
            AnimatedContentCard(
              delay: 400,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Related Topics',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TopicChip(
                        label: 'Chlorophyll',
                        color: Colors.green,
                      ),
                      TopicChip(
                        label: 'Sunlight',
                        color: Colors.amber,
                      ),
                      TopicChip(
                        label: 'Carbon Dioxide',
                        color: Colors.blue,
                      ),
                      TopicChip(
                        label: 'Water',
                        color: Colors.cyan,
                      ),
                      TopicChip(
                        label: 'Glucose',
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Quote card
            AnimatedContentCard(
              delay: 500,
              child: QuoteCard(
                quote: 'Plants are the lungs of our planet, converting CO2 into oxygen through photosynthesis',
                author: 'Science Fact',
                color: Colors.teal,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Info badges
            AnimatedContentCard(
              delay: 600,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InfoBadge(
                    text: 'Grade 7',
                    color: Colors.purple,
                    icon: Icons.school,
                  ),
                  InfoBadge(
                    text: 'NCERT',
                    color: Colors.blue,
                    icon: Icons.book,
                  ),
                  InfoBadge(
                    text: '20 mins read',
                    color: Colors.orange,
                    icon: Icons.access_time,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Main app to demonstrate all examples
class ContentDisplayApp extends StatelessWidget {
  const ContentDisplayApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Buddy',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        fontFamily: 'Inter', // You can use system font or add custom fonts
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Buddy Examples'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildExampleCard(
            context,
            'Simple Overview',
            'Basic content display with clean formatting',
            Icons.summarize,
            Colors.blue,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ChapterViewScreen(),
              ),
            ),
          ),
          _buildExampleCard(
            context,
            'Advanced Layout',
            'Tabbed interface with multiple content types',
            Icons.dashboard,
            Colors.purple,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AdvancedChapterView(
                  chapterData: {
                    'title': 'Nutrition in Plants',
                    'overview': 'Sample overview content...',
                    'read_mode': 'Sample read mode content...',
                    'must_know': 'Sample must know content...',
                  },
                ),
              ),
            ),
          ),
          _buildExampleCard(
            context,
            'Custom Components',
            'Individual widgets and animations',
            Icons.widgets,
            Colors.orange,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CustomContentExample(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExampleCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
