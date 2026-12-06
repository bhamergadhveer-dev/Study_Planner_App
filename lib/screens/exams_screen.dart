import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 9: EXAMS & NOTIFICATIONS
class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key});

  // Create one exam card.
  Widget examCard(
    String title,
    String details,
    String days,
    Color titleColor,
    Color cardColor,
    Color pillBg,
    Color pillFg,
  ) {
    return colorCard(
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Exam title and details.
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                ),
              ),

              SizedBox(height: 2),

              Text(
                details,
                style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
              ),
            ],
          ),

          // Exam countdown.
          colorPill(days, pillBg, pillFg),
        ],
      ),
      cardColor,
    );
  }

  // Create one notification card.
  Widget notification(IconData icon, Color color, String text) {
    return card(
      Row(
        children: [
          // Notification icon.
          Icon(icon, color: color, size: 22),

          SizedBox(width: 12),

          // Notification message.
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray,

      // Top navigation bar.
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,

        title: Text(
          "Exams & Notifications",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Main screen content.
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // UPCOMING EXAMS.
          sectionTitle("Upcoming Exams"),

          if (exams.isEmpty)
            card(
              Text(
                "No exams scheduled yet.",
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

          for (int i = 0; i < exams.length; i++)
            examCard(
              exams[i]["title"]!,
              exams[i]["details"]!,
              exams[i]["days"]!,
              i == 0 ? AppColors.accent : AppColors.ink,
              i == 0 ? AppColors.accentLight : Colors.white,
              i == 0 ? AppColors.accent : AppColors.grayMid,
              i == 0 ? Colors.white : AppColors.ink,
            ),

          // NOTIFICATIONS.
          sectionTitle("Notifications"),

          notification(
            Icons.notifications_active,
            AppColors.primary,
            tasks.any((task) => task["done"] != "true")
                ? "Reminder: ${tasks.firstWhere((task) => task["done"] != "true")["title"]} is still pending"
                : "No pending task reminders",
          ),

          notification(
            Icons.push_pin,
            AppColors.accent,
            studyBlocks.isNotEmpty
                ? "Study block: ${studyBlocks.last["title"]}"
                : "No study blocks scheduled",
          ),

          notification(
            Icons.check_circle,
            AppColors.subjectGreen,
            "You completed ${tasks.where((task) => task["done"] == "true" && task["dueDate"] == dateKey(DateTime.now())).length} tasks today — nice work!",
          ),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 2),
    );
  }
}
