// FILE: lib/services/auth_service.dart

import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/user_model.dart';

class AuthService {
  static User? _currentUser;
  static List<User>? _users;

  // Get current logged-in user
  static User? get currentUser => _currentUser;

  // Load users from JSON file
  static Future<void> loadUsers() async {
    if (_users != null) return; // Already loaded

    try {
      final String jsonString = await rootBundle.loadString('assets/config/users_config.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      _users = (jsonData['users'] as List)
          .map((user) => User.fromJson(user as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading users: $e');
      _users = [];
    }
  }

  // Authenticate user
  static Future<User?> login(String username, String password) async {
    await loadUsers();

    try {
      final user = _users?.firstWhere(
        (user) => user.username == username && user.password == password,
      );

      if (user != null) {
        _currentUser = user;
        return user;
      }
    } catch (e) {
      // User not found
      return null;
    }

    return null;
  }

  // Logout
  static void logout() {
    _currentUser = null;
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return _currentUser != null;
  }

  // Get current user's grade
  static int? getCurrentUserGrade() {
    return _currentUser?.grade;
  }

  // Get current user's name
  static String getCurrentUserName() {
    return _currentUser?.name ?? 'User';
  }
}
