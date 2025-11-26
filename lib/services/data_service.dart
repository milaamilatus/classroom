import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/lesson.dart';

class DataService {
  static const String _tokenKey = 'auth_token';
  static const String _baseUrl = 'http://localhost:8000/api'; // Adjust this to your Laravel server URL

  // Get stored auth token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Store auth token
  Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Clear auth token
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Helper method to make authenticated requests
  Future<http.Response> _authenticatedRequest(String method, String endpoint, {Map<String, dynamic>? body}) async {
    final token = await getToken();
    final url = Uri.parse('$_baseUrl$endpoint');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    switch (method.toUpperCase()) {
      case 'GET':
        return await http.get(url, headers: headers);
      case 'POST':
        return await http.post(url, headers: headers, body: json.encode(body));
      case 'PUT':
        return await http.put(url, headers: headers, body: json.encode(body));
      case 'DELETE':
        return await http.delete(url, headers: headers);
      default:
        throw Exception('Unsupported HTTP method: $method');
    }
  }

  // Sample lessons data (fallback)
  List<Lesson> _getSampleLessons() {
    return [
      Lesson(
        id: '1',
        title: 'Pengantar Matematika',
        description: 'Konsep dasar aljabar dan aritmatika',
        subject: 'Matematika',
        level: 1,
        content: 'Pelajaran ini mencakup operasi matematika dasar termasuk penjumlahan, pengurangan, perkalian, dan pembagian.',
        duration: 30,
        tags: ['aljabar', 'aritmatika', 'dasar'],
        quiz: [
          QuizQuestion(
            question: 'Berapa 2 + 2?',
            options: ['3', '4', '5', '6'],
            correctAnswerIndex: 1,
          ),
          QuizQuestion(
            question: 'Berapa 10 - 3?',
            options: ['6', '7', '8', '9'],
            correctAnswerIndex: 1,
          ),
        ],
      ),
      Lesson(
        id: '2',
        title: 'Konsep Fisika Dasar',
        description: 'Memahami gerak dan gaya',
        subject: 'Fisika',
        level: 1,
        content: 'Pelajari hukum Newton dan mekanika dasar.',
        duration: 45,
        tags: ['fisika', 'gerak', 'gaya'],
        quiz: [
          QuizQuestion(
            question: 'Apa satuan SI untuk gaya?',
            options: ['Newton', 'Joule', 'Watt', 'Pascal'],
            correctAnswerIndex: 0,
          ),
        ],
      ),
      Lesson(
        id: '3',
        title: 'Dasar-Dasar Kimia',
        description: 'Unsur, senyawa, dan reaksi',
        subject: 'Kimia',
        level: 2,
        content: 'Pengantar tabel periodik dan reaksi kimia.',
        duration: 40,
        tags: ['kimia', 'unsur', 'reaksi'],
        quiz: [
          QuizQuestion(
            question: 'Apa itu H2O?',
            options: ['Hidrogen', 'Air', 'Oksigen', 'Karbon dioksida'],
            correctAnswerIndex: 1,
          ),
        ],
      ),
      Lesson(
        id: '4',
        title: 'Aljabar Lanjutan',
        description: 'Persamaan kuadrat dan fungsi',
        subject: 'Matematika',
        level: 3,
        content: 'Menyelesaikan persamaan kuadrat dan memahami fungsi.',
        duration: 60,
        tags: ['aljabar', 'persamaan', 'fungsi'],
        quiz: [
          QuizQuestion(
            question: 'Apa rumus kuadrat?',
            options: ['x = -b ± √(b²-4ac)/2a', 'E=mc²', 'F=ma', 'PV=nRT'],
            correctAnswerIndex: 0,
          ),
        ],
      ),
    ];
  }

  // Authentication methods
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await setToken(data['token']);
        return data;
      } else {
        // If API fails, fall back to demo login
        return _demoLogin(email, password);
      }
    } catch (e) {
      // If network fails, fall back to demo login
      return _demoLogin(email, password);
    }
  }

  // Fallback demo login
  Future<Map<String, dynamic>> _demoLogin(String email, String password) async {
    if (email.isNotEmpty && password.isNotEmpty) {
      final demoUser = {
        'user': {
          'id': '1',
          'name': 'Siswa',
          'email': email,
          'level': 1,
          'preferred_subjects': ['Matematika', 'Fisika'],
          'completed_lessons': [],
        },
        'token': 'demo_token_${DateTime.now().millisecondsSinceEpoch}',
      };
      await setToken(demoUser['token'] as String);
      return demoUser;
    } else {
      throw Exception('Email dan password harus diisi');
    }
  }

  Future<void> logout() async {
    try {
      await _authenticatedRequest('POST', '/logout');
    } catch (e) {
      // Ignore API errors during logout
    }
    await clearToken();
  }

  // User methods
  Future<User> getCurrentUser() async {
    try {
      final response = await _authenticatedRequest('GET', '/user');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data);
      } else {
        // Fallback to demo user
        return _getDemoUser();
      }
    } catch (e) {
      // Fallback to demo user
      return _getDemoUser();
    }
  }

  User _getDemoUser() {
    return User(
      id: '1',
      name: 'Siswa',
      email: 'demo@example.com',
      level: 1,
      preferredSubjects: ['Matematika', 'Fisika'],
      completedLessons: [],
    );
  }

  // Lesson methods
  Future<List<Lesson>> getLessons() async {
    try {
      final response = await _authenticatedRequest('GET', '/lessons');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((lesson) => Lesson.fromJson(lesson)).toList();
      } else {
        // Fallback to sample lessons
        return _getSampleLessons();
      }
    } catch (e) {
      // Fallback to sample lessons
      return _getSampleLessons();
    }
  }

  Future<Lesson> getLesson(String id) async {
    final response = await _authenticatedRequest('GET', '/lessons/$id');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Lesson.fromJson(data);
    } else {
      throw Exception('Failed to get lesson: ${response.body}');
    }
  }

  Future<List<Lesson>> getRecommendedLessons() async {
    try {
      final response = await _authenticatedRequest('GET', '/lessons/recommended');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((lesson) => Lesson.fromJson(lesson)).toList();
      } else {
        // Fallback to simple recommendation logic
        return _getRecommendedLessonsFallback();
      }
    } catch (e) {
      // Fallback to simple recommendation logic
      return _getRecommendedLessonsFallback();
    }
  }

  List<Lesson> _getRecommendedLessonsFallback() {
    // Simple recommendation - return first 3 lessons
    return _getSampleLessons().take(3).toList();
  }

  Future<User> completeLesson(String lessonId) async {
    try {
      final response = await _authenticatedRequest('POST', '/lessons/$lessonId/complete');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data['user']);
      } else {
        // Fallback - return current user (no actual update)
        return _getDemoUser();
      }
    } catch (e) {
      // Fallback - return current user (no actual update)
      return _getDemoUser();
    }
  }

  Future<User> updateUserPreferences(List<String> subjects) async {
    try {
      final response = await _authenticatedRequest('POST', '/user/preferences', body: {
        'preferred_subjects': subjects,
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data['user']);
      } else {
        // Fallback - return demo user with updated preferences
        return User(
          id: '1',
          name: 'Siswa',
          email: 'demo@example.com',
          level: 1,
          preferredSubjects: subjects,
          completedLessons: [],
        );
      }
    } catch (e) {
      // Fallback - return demo user with updated preferences
      return User(
        id: '1',
        name: 'Siswa',
        email: 'demo@example.com',
        level: 1,
        preferredSubjects: subjects,
        completedLessons: [],
      );
    }
  }
}