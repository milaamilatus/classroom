import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/lesson.dart';
import '../models/lesson.dart' as lesson_models;

class LessonDetailScreen extends StatefulWidget {
  final String lessonId;

  const LessonDetailScreen({super.key, required this.lessonId});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  int _currentQuestionIndex = 0;
  List<int> _selectedAnswers = [];
  bool _showResults = false;

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final lesson = appProvider.lessons.firstWhere(
      (l) => l.id == widget.lessonId,
      orElse: () => throw Exception('Lesson not found'),
    );

    final isCompleted = appProvider.currentUser?.completedLessons.contains(lesson.id) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lesson info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${lesson.subject} • Level ${lesson.level} • ${lesson.duration} min',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(lesson.description),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Lesson content
            const Text(
              'Konten Pelajaran',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                lesson.content,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            ),
            const SizedBox(height: 24),

            // Quiz section
            if (lesson.quiz.isNotEmpty) ...[
              const Text(
                'Pemeriksaan Pengetahuan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (!_showResults)
                _buildQuiz(lesson)
              else
                _buildQuizResults(lesson),
            ],

            const SizedBox(height: 24),

            // Complete button
            if (!isCompleted && (_showResults || lesson.quiz.isEmpty))
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    await appProvider.completeLesson(lesson.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pelajaran selesai!')),
                      );
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Tandai sebagai Selesai'),
                ),
              )
            else if (isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text(
                      'Pelajaran Selesai',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuiz(Lesson lesson) {
    if (_currentQuestionIndex >= lesson.quiz.length) {
      return Column(
        children: [
          const Text('Kuis selesai!'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _showResults = true;
              });
            },
            child: const Text('Lihat Hasil'),
          ),
        ],
      );
    }

    final question = lesson.quiz[_currentQuestionIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pertanyaan ${_currentQuestionIndex + 1} dari ${lesson.quiz.length}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          question.question,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          question.options.length,
          (index) => RadioListTile<int>(
            title: Text(question.options[index]),
            value: index,
            groupValue: _selectedAnswers.length > _currentQuestionIndex
                ? _selectedAnswers[_currentQuestionIndex]
                : null,
            onChanged: (value) {
              setState(() {
                if (_selectedAnswers.length <= _currentQuestionIndex) {
                  _selectedAnswers.addAll(List.filled(
                    _currentQuestionIndex - _selectedAnswers.length + 1,
                    -1,
                  ));
                }
                _selectedAnswers[_currentQuestionIndex] = value!;
              });
            },
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            if (_currentQuestionIndex > 0)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _currentQuestionIndex--;
                  });
                },
                child: const Text('Sebelumnya'),
              ),
            const Spacer(),
            ElevatedButton(
              onPressed: _selectedAnswers.length > _currentQuestionIndex &&
                      _selectedAnswers[_currentQuestionIndex] != -1
                  ? () {
                      setState(() {
                        _currentQuestionIndex++;
                      });
                    }
                  : null,
              child: Text(
                _currentQuestionIndex == lesson.quiz.length - 1
                    ? 'Selesai'
                    : 'Selanjutnya',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuizResults(Lesson lesson) {
    int correctAnswers = 0;

    for (int i = 0; i < lesson.quiz.length; i++) {
      if (_selectedAnswers.length > i &&
          _selectedAnswers[i] == lesson.quiz[i].correctAnswerIndex) {
        correctAnswers++;
      }
    }

    final score = (correctAnswers / lesson.quiz.length * 100).round();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: score >= 70 ? Colors.green[100] : Colors.red[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                'Skor Anda: $score%',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: score >= 70 ? Colors.green[800] : Colors.red[800],
                ),
              ),
              Text(
                '$correctAnswers dari ${lesson.quiz.length} benar',
                style: TextStyle(
                  color: score >= 70 ? Colors.green[700] : Colors.red[700],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          lesson.quiz.length,
          (index) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.quiz[index].question,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jawaban Anda: ${lesson.quiz[index].options[_selectedAnswers[index]]}',
                    style: TextStyle(
                      color: _selectedAnswers[index] == lesson.quiz[index].correctAnswerIndex
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  if (_selectedAnswers[index] != lesson.quiz[index].correctAnswerIndex)
                    Text(
                      'Jawaban benar: ${lesson.quiz[index].options[lesson.quiz[index].correctAnswerIndex]}',
                      style: const TextStyle(color: Colors.green),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}