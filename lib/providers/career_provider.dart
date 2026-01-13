import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/career_models.dart';

class CareerProvider extends ChangeNotifier {
  Map<String, Career> _careers = {};
  List<String> _savedGoals = [];
  bool _isLoading = true;
  String? _error;

  Map<String, Career> get careers => _careers;
  List<String> get savedGoals => _savedGoals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get saved career objects
  List<Career> get savedCareers {
    return _savedGoals
        .map((id) => _careers[id])
        .where((career) => career != null)
        .cast<Career>()
        .toList();
  }

  CareerProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadCareers();
    await loadSavedGoals();
  }

  // Load careers from JSON
  Future<void> loadCareers() async {
    try {
      _isLoading = true;
      notifyListeners();

      final String jsonString =
          await rootBundle.loadString('assets/data/careers.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      _careers = jsonData.map(
        (key, value) => MapEntry(key, Career.fromJson(value)),
      );

      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load careers: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load saved goals from SharedPreferences
  Future<void> loadSavedGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedGoals = prefs.getStringList('saved_career_goals') ?? [];
      notifyListeners();
    } catch (e) {
      print('Error loading saved goals: $e');
    }
  }

  // Save goal
  Future<void> saveGoal(String careerId) async {
    if (!_savedGoals.contains(careerId)) {
      _savedGoals.add(careerId);
      await _persistGoals();
      notifyListeners();
    }
  }

  // Remove goal
  Future<void> removeGoal(String careerId) async {
    _savedGoals.remove(careerId);
    await _persistGoals();
    notifyListeners();
  }

  // Check if goal is saved
  bool isGoalSaved(String careerId) {
    return _savedGoals.contains(careerId);
  }

  // Persist goals to SharedPreferences
  Future<void> _persistGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('saved_career_goals', _savedGoals);
    } catch (e) {
      print('Error persisting goals: $e');
    }
  }

  // Get career by ID
  Career? getCareer(String id) {
    return _careers[id];
  }

  // Get all careers as list
  List<Career> getAllCareers() {
    return _careers.values.toList();
  }
}
