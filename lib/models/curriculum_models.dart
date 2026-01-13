// FILE: lib/models/curriculum_models.dart

class Chapter {
  final int number;
  final String title;

  Chapter({
    required this.number,
    required this.title,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      number: json['number'] as int,
      title: json['title'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'title': title,
    };
  }
}

class Subject {
  final String id;
  final String name;
  final String emoji;
  final String color;
  final int totalChapters;
  final List<Chapter> chapters;

  Subject({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.totalChapters,
    required this.chapters,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      color: json['color'] as String,
      totalChapters: json['totalChapters'] as int,
      chapters: (json['chapters'] as List)
          .map((c) => Chapter.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'color': color,
      'totalChapters': totalChapters,
      'chapters': chapters.map((c) => c.toJson()).toList(),
    };
  }
}

class Grade {
  final String name;
  final String description;
  final String emoji;
  final List<Subject> subjects;

  Grade({
    required this.name,
    required this.description,
    required this.emoji,
    required this.subjects,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      name: json['name'] as String,
      description: json['description'] as String,
      emoji: json['emoji'] as String,
      subjects: (json['subjects'] as List)
          .map((s) => Subject.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'emoji': emoji,
      'subjects': subjects.map((s) => s.toJson()).toList(),
    };
  }
}
