// FILE: lib/screens/notifications_settings_screen.dart

import 'package:flutter/material.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  bool pushNotifications = true;
  bool studyReminders = true;
  bool quizReminders = true;
  bool achievementAlerts = true;
  bool weeklyReports = true;
  bool parentUpdates = false;
  bool emailNotifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Manage your notification preferences',
              style: TextStyle(
                color: Color(0xFF666666),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Push Notifications',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF222222),
                          ),
                        ),
                        Text(
                          'Enable all push notifications',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: pushNotifications,
                    onChanged: (value) => setState(() => pushNotifications = value),
                    activeColor: const Color(0xFF3E68FF),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Study & Learning',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
              ),
            ),
            const SizedBox(height: 12),
            _buildNotificationTile(
              'Study Reminders',
              'Daily reminders for study goals',
              studyReminders,
              (value) => setState(() => studyReminders = value),
            ),
            _buildNotificationTile(
              'Quiz Reminders',
              'Alerts for pending quizzes',
              quizReminders,
              (value) => setState(() => quizReminders = value),
            ),
            _buildNotificationTile(
              'Achievement Alerts',
              'Celebrate milestones & badges',
              achievementAlerts,
              (value) => setState(() => achievementAlerts = value),
            ),
            const SizedBox(height: 24),
            const Text(
              'Reports',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
              ),
            ),
            const SizedBox(height: 12),
            _buildNotificationTile(
              'Weekly Progress Reports',
              'Summary of your learning',
              weeklyReports,
              (value) => setState(() => weeklyReports = value),
            ),
            _buildNotificationTile(
              'Parent Updates',
              'Share progress with parents',
              parentUpdates,
              (value) => setState(() => parentUpdates = value),
            ),
            const SizedBox(height: 24),
            const Text(
              'Email',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
              ),
            ),
            const SizedBox(height: 12),
            _buildNotificationTile(
              'Email Notifications',
              'Receive updates via email',
              emailNotifications,
              (value) => setState(() => emailNotifications = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF222222),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF3E68FF),
          ),
        ],
      ),
    );
  }
}
