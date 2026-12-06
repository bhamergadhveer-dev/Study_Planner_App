import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 5: SUBJECT DETAILS
class SubjectDetailsScreen extends StatefulWidget {
  const SubjectDetailsScreen({super.key});

  @override
  State<SubjectDetailsScreen> createState() => _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<SubjectDetailsScreen> {
  Map<String, String> _selectedSubject() {
    Object? argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is Map<String, String>) return argument;
    return subjects.first;
  }

  Future<void> _handleSubjectAction(String action) async {
    Map<String, String> subject = _selectedSubject();
    if (action == "edit") {
      Object? result = await Navigator.pushNamed(
        context,
        "/add-subject",
        arguments: subject,
      );
      if (!mounted) return;
      if (result == "edited") {
        setState(() {});
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Subject updated.")));
      }
      return;
    }

    String name = subject["name"]!;
    if (!await confirmDelete(context, "subject '$name'") || !mounted) return;
    subjects.removeWhere((item) => identical(item, subject));
    tasks.removeWhere((task) => task["subject"] == name);
    exams.removeWhere((exam) => exam["subject"] == name);
    Navigator.pop(context, "deleted");
  }

  Widget _courseInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Map<String, String> subject = _selectedSubject();
    String subjectName = subject["name"]!;
    List<MapEntry<String, String>> courseInformation = [
      MapEntry("Course code", subject["code"] ?? ""),
      MapEntry("Credit hours", subject["creditHours"] ?? ""),
      MapEntry("Teacher", subject["teacher"] ?? ""),
    ].where((item) => item.value.isNotEmpty).toList();
    List<Map<String, String>> subjectTasks = tasks
        .where((task) => task["subject"] == subjectName)
        .toList();
    List<Map<String, String>> subjectExams = exams
        .where((exam) => exam["subject"] == subjectName)
        .toList();
    int completedCount = subjectTasks
        .where((task) => task["done"] == "true")
        .length;
    int pendingCount = subjectTasks.length - completedCount;
    int percent = subjectTasks.isEmpty
        ? 0
        : (completedCount * 100 / subjectTasks.length).round();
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
          subjectName,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [recordMenu(onSelected: _handleSubjectAction)],
      ),

      // Main screen content.
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          if (courseInformation.isNotEmpty) ...[
            sectionTitle("Course Information"),
            card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (MapEntry<String, String> item in courseInformation)
                    _courseInfoRow(item.key, item.value),
                ],
              ),
            ),
          ],

          // 1. Overall progress card.
          colorCard(
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Overall Progress",
                      style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "$percent% complete",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),

                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.accent,
                  child: Text(
                    "$percent%",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            AppColors.accentLight,
          ),

          // 2. Task breakdown.
          sectionTitle("Task Breakdown"),

          card(
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Completed", style: TextStyle(fontSize: 13)),
                    Text(
                      "$completedCount",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8),

                progressBar(percent, AppColors.primary, AppColors.grayMid),

                SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Pending", style: TextStyle(fontSize: 13)),
                    Text(
                      "$pendingCount",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 3. Assignments.
          sectionTitle("Assignments"),

          if (subjectTasks.isEmpty && subjectExams.isEmpty)
            card(
              Text(
                "No tasks or exams for this subject yet.",
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

          for (Map<String, String> task in subjectTasks)
            taskRow(
              task["title"]!,
              task["done"] == "true" ? "Completed" : _dueLabel(task["dueDate"]),
              task["done"] == "true",
              SizedBox(),
            ),

          for (Map<String, String> exam in subjectExams)
            taskRow(exam["title"]!, exam["details"]!, false, pill("Exam")),

          // 4. Notes and resources.
          SizedBox(height: 11),

          sectionTitle("Notes & Resources"),

          card(
            Row(
              children: [
                Icon(Icons.description, color: AppColors.accent),
                SizedBox(width: 10),
                Text(
                  subject["resource"] ?? "$subjectName study materials",
                  style: TextStyle(fontSize: 13, color: AppColors.ink),
                ),
              ],
            ),
          ),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 1),
    );
  }

  String _dueLabel(String? value) {
    DateTime? dueDate = readDate(value);
    if (dueDate == null) return "No due date";
    return "Due ${dueDate.month}/${dueDate.day}";
  }
}
