// FILE: lib/services/study_plan_manager.dart

class StudyPlanManager {
  // Singleton pattern - one instance for the whole app
  static final StudyPlanManager _instance = StudyPlanManager._internal();
  factory StudyPlanManager() => _instance;
  StudyPlanManager._internal();

  // List to store all saved plans
  final List<SavedStudyPlan> _plans = [];

  // Get all plans
  List<SavedStudyPlan> get plans => List.unmodifiable(_plans);

  // Add a new plan
  void addPlan(SavedStudyPlan plan) {
    _plans.add(plan);
  }

  // Remove a plan
  void removePlan(int index) {
    if (index >= 0 && index < _plans.length) {
      _plans.removeAt(index);
    }
  }

  // Get plan count
  int get planCount => _plans.length;

  // Clear all plans
  void clearAll() {
    _plans.clear();
  }
}

// Data model for saved study plans
class SavedStudyPlan {
  final String subject;
  final List<int> chapters;
  final String timeAvailable;
  final int days;
  final String preferredTime;
  final DateTime createdAt;

  SavedStudyPlan({
    required this.subject,
    required this.chapters,
    required this.timeAvailable,
    required this.days,
    required this.preferredTime,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Helper method to get chapter count
  int get chapterCount => chapters.length;
}
