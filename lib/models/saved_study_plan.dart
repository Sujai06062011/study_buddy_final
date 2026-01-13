// FILE: lib/models/saved_study_plan.dart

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
}
