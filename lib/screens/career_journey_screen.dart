import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/career_provider.dart';
import '../models/career_models.dart';
import '../constants/career_utils.dart';
import '../services/auth_service.dart';
import 'my_goals_screen.dart';

class CareerJourneyScreen extends StatefulWidget {
  final String careerId;

  const CareerJourneyScreen({Key? key, required this.careerId})
      : super(key: key);

  @override
  State<CareerJourneyScreen> createState() => _CareerJourneyScreenState();
}

class _CareerJourneyScreenState extends State<CareerJourneyScreen> {
  String? _expandedStepId;
  String _userName = 'Student';
  int? _userGrade;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = AuthService.getCurrentUserName();
    final grade = AuthService.getCurrentUserGrade();
    
    setState(() {
      _userName = name;
      _userGrade = grade;
    });
  }

  void _toggleStep(String stepId) {
    setState(() {
      _expandedStepId = _expandedStepId == stepId ? null : stepId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CareerProvider>(
      builder: (context, careerProvider, child) {
        final career = careerProvider.getCareer(widget.careerId);

        if (career == null) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: const Center(
              child: Text('Career not found'),
            ),
          );
        }

        final careerColor = hexToColor(career.color);
        final isGoalSaved = careerProvider.isGoalSaved(widget.careerId);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                Text(
                  career.icon,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    career.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: const Color(0xFFF0F0F0),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.spacing24),
                  child: Column(
                    children: [
                      // Subtitle
                      Text(
                        career.subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      
                      // Journey Timeline with Collapsible Cards
                      _buildCollapsibleTimeline(career),
                    ],
                  ),
                ),
              ),
              
              // Action Button
              _buildActionButton(
                context,
                careerColor,
                isGoalSaved,
                careerProvider,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCollapsibleTimeline(Career career) {
    return Column(
      children: List.generate(
        career.steps.length,
        (index) {
          final step = career.steps[index];
          final isLast = index == career.steps.length - 1;
          final isExpanded = _expandedStepId == step.id;
          final nextStepExpanded = index < career.steps.length - 1 
              ? _expandedStepId == career.steps[index + 1].id 
              : false;
          
          return _CollapsibleStepCard(
            step: step,
            isLast: isLast,
            isExpanded: isExpanded,
            nextStepExpanded: nextStepExpanded,
            onToggle: () => _toggleStep(step.id),
            userName: _userName,
            userGrade: _userGrade,
          );
        },
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    Color careerColor,
    bool isGoalSaved,
    CareerProvider careerProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spacing24),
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
        child: SizedBox(
          width: double.infinity,
          height: AppSizes.buttonHeight,
          child: ElevatedButton(
            onPressed: isGoalSaved
                ? null
                : () async {
                    await careerProvider.saveGoal(widget.careerId);
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyGoalsScreen(),
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: isGoalSaved
                  ? AppColors.textSecondary.withOpacity(0.3)
                  : careerColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              disabledBackgroundColor:
                  AppColors.textSecondary.withOpacity(0.3),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isGoalSaved ? '✅' : '🎯',
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  isGoalSaved ? 'Already in Goals' : 'Set as My Goal',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapsibleStepCard extends StatelessWidget {
  final CareerStep step;
  final bool isLast;
  final bool isExpanded;
  final bool nextStepExpanded;
  final VoidCallback onToggle;
  final String userName;
  final int? userGrade;

  const _CollapsibleStepCard({
    required this.step,
    required this.isLast,
    required this.isExpanded,
    required this.nextStepExpanded,
    required this.onToggle,
    required this.userName,
    required this.userGrade,
  });

  @override
  Widget build(BuildContext context) {
    final stepColor = hexToColor(step.color);
    final bgColor = hexToColor(step.bgColor);

    return Stack(
      children: [
        // Timeline Line (Left Side)
        if (!isLast)
          Positioned(
            left: 20, // Align with icon center (40px icon / 2)
            top: 56, // Below the icon
            child: Container(
              width: 2,
              height: isExpanded ? 120 : (nextStepExpanded ? 120 : 40),
              color: const Color(0xFFE5E7EB),
            ),
          ),
        
        // Step Card
        Container(
          margin: const EdgeInsets.only(bottom: 12), // Reduced from 16
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: stepColor.withOpacity(0.25),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              // Header (Always Visible - Clickable)
              InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Icon Circle
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: stepColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            step.icon,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Title
                      Expanded(
                        child: Text(
                          step.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: stepColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      
                      // Chevron Icon
                      AnimatedRotation(
                        turns: isExpanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          Icons.chevron_right,
                          color: stepColor,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Expandable Content
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: stepColor.withOpacity(0.12),
                        width: 1,
                      ),
                    ),
                  ),
                  child: _buildStepContent(step, stepColor),
                ),
                crossFadeState: isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent(CareerStep step, Color stepColor) {
    switch (step.id) {
      case 'current':
        return _buildCurrentStep(step);
      case 'preparation':
        return _buildPreparationStep(step, stepColor);
      case 'exams':
        return _buildExamsStep(step, stepColor);
      case 'colleges':
        return _buildCollegesStep(step, stepColor);
      case 'education':
        return _buildEducationStep(step, stepColor);
      case 'career':
        return _buildCareerStep(step, stepColor);
      case 'abroad':
        return _buildAbroadStep(step, stepColor);
      case 'dream':
        return _buildDreamStep(step, stepColor);
      default:
        return const SizedBox.shrink();
    }
  }

  // Current Position Step
  Widget _buildCurrentStep(CareerStep step) {
    final gradeText = userGrade != null ? 'Grade $userGrade Student' : 'Student';
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            gradeText,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            step.data['description'] as String,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Preparation Phase Step
  Widget _buildPreparationStep(CareerStep step, Color stepColor) {
    final duration = step.data['duration'] as String;
    final subjects = (step.data['subjects'] as List)
        .map((s) => Subject.fromJson(s))
        .toList();
    
    // Calculate dynamic duration based on user's current grade
    String displayDuration = duration;
    if (userGrade != null && userGrade! >= 7 && userGrade! <= 12) {
      final yearsRemaining = 12 - userGrade! + 1;
      displayDuration = 'Grades $userGrade-12 • $yearsRemaining ${yearsRemaining == 1 ? 'year' : 'years'}';
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Duration
          Text(
            displayDuration,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          // Focus Subjects
          const Text(
            'Focus Subjects:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          
          // Subject List
          ...subjects.map((subject) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subject.name,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Row(
                    children: List.generate(
                      subject.importance,
                      (index) => const Text(
                        '⭐',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 16),
          
          // View Study Plan Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFB800),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'View Study Plan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Continue with other step types... (truncated for length)
  // Copy the remaining build methods from the previous implementation
  // but wrap them in proper padding

  Widget _buildExamsStep(CareerStep step, Color stepColor) {
    final duration = step.data['duration'] as String?;
    final exams = step.data['exams'] as List?;

    if (exams == null || exams.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (duration != null) ...[
            Text(
              duration,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          
          ...exams.map((examData) {
            final exam = Exam.fromJson(examData);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFFFE8E8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${exam.name} (${exam.fullName})',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: stepColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildExamDetail('Total Marks:', exam.totalMarks),
                  _buildExamDetail('Required Score:', exam.requiredScore),
                  _buildExamDetail('Duration:', exam.duration),
                  _buildExamDetail('Subjects:', exam.subjects),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 8),
          
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: stepColor, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'View Exam Pattern',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: stepColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.open_in_new, size: 14, color: stepColor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollegesStep(CareerStep step, Color stepColor) {
    final colleges = step.data['colleges'] as List?;

    if (colleges == null || colleges.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ...colleges.take(5).map((collegeData) {
            final college = College.fromJson(collegeData);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: hexToColor(step.bgColor),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${college.rank}. ${college.name}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '💰 ${college.fees}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '⭐ Rank ${college.rank}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: stepColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 8),
          
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: stepColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'View All Colleges',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationStep(CareerStep step, Color stepColor) {
    final duration = step.data['duration'] as String?;
    final educationData = step.data['education'] as Map<String, dynamic>?;

    if (educationData == null) {
      return const SizedBox.shrink();
    }

    final education = Education.fromJson(educationData);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (duration != null)
            Text(
              duration,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          const SizedBox(height: 12),
          
          _buildEducationDetail('Course Duration:', education.courseDuration),
          if (education.internship != null)
            _buildEducationDetail('Internship:', education.internship!),
          _buildEducationDetail('Total Cost:', education.totalCost),
          
          Text(
            education.costNote,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: 12),
          
          const Text(
            'Specializations:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          
          ...education.specialization.map((spec) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '🎓 ${spec.name} - ${spec.duration}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEducationDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            '$label ',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCareerStep(CareerStep step, Color stepColor) {
    final opportunities = step.data['opportunities'] as List?;

    if (opportunities == null || opportunities.isEmpty) {
      return const SizedBox.shrink();
    }

    final oppList = opportunities
        .map((o) => Opportunity.fromJson(o))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ...oppList.map((opp) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Text(
                    opp.icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      opp.role,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    opp.salary,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: stepColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 8),
          
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: stepColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Explore All Career Paths',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbroadStep(CareerStep step, Color stepColor) {
    final abroad = step.data['abroad'] as List?;

    if (abroad == null || abroad.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ...abroad.map((abroadData) {
            final opportunity = AbroadOpportunity.fromJson(abroadData);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: hexToColor(step.bgColor),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        opportunity.flag,
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opportunity.country,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            opportunity.exam,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '💰 Salary: ${opportunity.salary}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: stepColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 8),
          
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: stepColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Learn More About Moving Abroad',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.open_in_new, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDreamStep(CareerStep step, Color stepColor) {
    final dreamIcon = step.data['dreamIcon'] as String;
    final dreamTitle = step.data['dreamTitle'] as String;
    final dreamSubtitle = step.data['dreamSubtitle'] as String;
    final dreamQuote = step.data['dreamQuote'] as String;
    
    // Replace placeholder name with actual user name
    final displayTitle = dreamTitle.replaceAll('[Student Name]', userName)
                                   .replaceAll('Dhanvanth', userName);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            dreamIcon,
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 12),
          Text(
            displayTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            dreamSubtitle,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            '"$dreamQuote"',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF999999),
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}