import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/lesson.dart';
import '../services/data_service.dart';

class AppProvider with ChangeNotifier {
  User? _currentUser;
  List<Lesson> _lessons = [];
  List<Lesson> _recommendedLessons = [];
  final DataService _dataService = DataService();

  User? get currentUser => _currentUser;
  List<Lesson> get lessons => _lessons;
  List<Lesson> get recommendedLessons => _recommendedLessons;

  bool get isLoggedIn => _currentUser != null;

  Future<void> initialize() async {
    try {
      final token = await _dataService.getToken();
      if (token != null) {
        _currentUser = await _dataService.getCurrentUser();
        _lessons = await _dataService.getLessons();
        _recommendedLessons = await _dataService.getRecommendedLessons();
      }
    } catch (e) {
      // Token might be invalid, clear it
      await _dataService.clearToken();
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final result = await _dataService.login(email, password);
    _currentUser = User.fromJson(result['user']);
    _lessons = await _dataService.getLessons();
    _recommendedLessons = await _dataService.getRecommendedLessons();
    notifyListeners();
  }

  Future<void> logout() async {
    await _dataService.logout();
    _currentUser = null;
    _lessons = [];
    _recommendedLessons = [];
    notifyListeners();
  }

  Future<void> completeLesson(String lessonId) async {
    _currentUser = await _dataService.completeLesson(lessonId);
    _recommendedLessons = await _dataService.getRecommendedLessons();
    notifyListeners();
  }

  Future<void> updateUserPreferences(List<String> subjects) async {
    _currentUser = await _dataService.updateUserPreferences(subjects);
    _recommendedLessons = await _dataService.getRecommendedLessons();
    notifyListeners();
  }

  Future<void> updateUserLevel(int level) async {
    // This method might not be needed anymore since level is managed server-side
    // But keeping it for potential future use
    notifyListeners();
  }
}