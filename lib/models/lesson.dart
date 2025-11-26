class Lesson {
  final String id;
  final String title;
  final String description;
  final String subject;
  final int level; // 1-10
  final String content; // Could be video URL or text
  final List<QuizQuestion> quiz;
  final int duration; // in minutes
  final List<String> tags;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.level,
    required this.content,
    this.quiz = const [],
    required this.duration,
    this.tags = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'level': level,
      'content': content,
      'quiz': quiz.map((q) => q.toJson()).toList(),
      'duration': duration,
      'tags': tags,
    };
  }

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'].toString(),
      title: json['title'],
      description: json['description'],
      subject: json['subject'],
      level: json['level'],
      content: json['content'],
      quiz: (json['quiz_questions'] as List<dynamic>?)
          ?.map((q) => QuizQuestion.fromJson(q))
          .toList() ?? (json['quiz'] as List<dynamic>?)
          ?.map((q) => QuizQuestion.fromJson(q))
          .toList() ?? [],
      duration: json['duration'],
      tags: List<String>.from(json['tags'] ?? []),
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
    };
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'],
    );
  }
}