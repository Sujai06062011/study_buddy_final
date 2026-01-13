// Models for Career Exploration Feature

class Career {
  final String id;
  final String title;
  final String icon;
  final String subtitle;
  final String color;
  final List<CareerStep> steps;

  Career({
    required this.id,
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.color,
    required this.steps,
  });

  factory Career.fromJson(Map<String, dynamic> json) {
    return Career(
      id: json['id'] as String,
      title: json['title'] as String,
      icon: json['icon'] as String,
      subtitle: json['subtitle'] as String,
      color: json['color'] as String,
      steps: (json['steps'] as List)
          .map((step) => CareerStep.fromJson(step))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'subtitle': subtitle,
      'color': color,
      'steps': steps.map((step) => step.toJson()).toList(),
    };
  }
}

class CareerStep {
  final String id;
  final String title;
  final String icon;
  final String color;
  final String bgColor;
  final Map<String, dynamic> data;

  CareerStep({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.data,
  });

  factory CareerStep.fromJson(Map<String, dynamic> json) {
    return CareerStep(
      id: json['id'] as String,
      title: json['title'] as String,
      icon: json['icon'] as String,
      color: json['color'] as String,
      bgColor: json['bgColor'] as String,
      data: json['data'] as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'color': color,
      'bgColor': bgColor,
      'data': data,
    };
  }
}

class Subject {
  final String name;
  final int importance;

  Subject({
    required this.name,
    required this.importance,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      name: json['name'] as String,
      importance: json['importance'] as int,
    );
  }
}

class Exam {
  final String name;
  final String fullName;
  final String totalMarks;
  final String requiredScore;
  final String duration;
  final String subjects;

  Exam({
    required this.name,
    required this.fullName,
    required this.totalMarks,
    required this.requiredScore,
    required this.duration,
    required this.subjects,
  });

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      name: json['name'] as String,
      fullName: json['fullName'] as String,
      totalMarks: json['totalMarks'] as String,
      requiredScore: json['requiredScore'] as String,
      duration: json['duration'] as String,
      subjects: json['subjects'] as String,
    );
  }
}

class College {
  final String name;
  final String fees;
  final int rank;

  College({
    required this.name,
    required this.fees,
    required this.rank,
  });

  factory College.fromJson(Map<String, dynamic> json) {
    return College(
      name: json['name'] as String,
      fees: json['fees'] as String,
      rank: json['rank'] as int,
    );
  }
}

class Education {
  final String duration;
  final String courseDuration;
  final String? internship;
  final String totalCost;
  final String costNote;
  final List<Specialization> specialization;

  Education({
    required this.duration,
    required this.courseDuration,
    this.internship,
    required this.totalCost,
    required this.costNote,
    required this.specialization,
  });

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      duration: json['duration'] as String,
      courseDuration: json['courseDuration'] as String,
      internship: json['internship'] as String?,
      totalCost: json['totalCost'] as String,
      costNote: json['costNote'] as String,
      specialization: (json['specialization'] as List)
          .map((s) => Specialization.fromJson(s))
          .toList(),
    );
  }
}

class Specialization {
  final String name;
  final String duration;

  Specialization({
    required this.name,
    required this.duration,
  });

  factory Specialization.fromJson(Map<String, dynamic> json) {
    return Specialization(
      name: json['name'] as String,
      duration: json['duration'] as String,
    );
  }
}

class Opportunity {
  final String role;
  final String icon;
  final String salary;

  Opportunity({
    required this.role,
    required this.icon,
    required this.salary,
  });

  factory Opportunity.fromJson(Map<String, dynamic> json) {
    return Opportunity(
      role: json['role'] as String,
      icon: json['icon'] as String,
      salary: json['salary'] as String,
    );
  }
}

class AbroadOpportunity {
  final String country;
  final String flag;
  final String exam;
  final String salary;

  AbroadOpportunity({
    required this.country,
    required this.flag,
    required this.exam,
    required this.salary,
  });

  factory AbroadOpportunity.fromJson(Map<String, dynamic> json) {
    return AbroadOpportunity(
      country: json['country'] as String,
      flag: json['flag'] as String,
      exam: json['exam'] as String,
      salary: json['salary'] as String,
    );
  }
}
