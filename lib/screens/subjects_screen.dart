import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 4: SUBJECTS

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final TextEditingController searchController = TextEditingController();

  // Colors used for subject icons.
  List<Color> squareColors = [
    AppColors.primary,
    AppColors.accent,
    AppColors.subjectGreen,
    AppColors.subjectGold,
  ];

  List<Map<String, String>> get visibleSubjects {
    String query = searchController.text.trim().toLowerCase();
    return subjects.where((subject) {
      return subject["name"]!.toLowerCase().contains(query);
    }).toList();
  }

  String subjectInfo(String name) {
    int taskCount = tasks.where((task) => task["subject"] == name).length;
    int examCount = exams.where((exam) => exam["subject"] == name).length;
    String taskLabel = taskCount == 1 ? "task" : "tasks";
    String examLabel = examCount == 1 ? "exam" : "exams";
    return "$taskCount $taskLabel · $examCount $examLabel";
  }

  String subjectProgress(String name, String fallback) {
    List<Map<String, String>> subjectTasks = tasks
        .where((task) => task["subject"] == name)
        .toList();
    if (subjectTasks.isEmpty) return fallback;
    int completed = subjectTasks.where((task) => task["done"] == "true").length;
    return "${(completed * 100 / subjectTasks.length).round()}%";
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Creates one subject card.
  Widget subjectItem(
    BuildContext context,
    String initials,
    String name,
    String info,
    String percent,
    Color squareColor,
    Color pillBg,
    Color pillFg,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          "/subject-details",
          arguments: subjects.firstWhere((subject) => subject["name"] == name),
        );
      },
      child: card(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Subject icon and information.
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: squareColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                SizedBox(width: 11),

                // Subject name and details.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      info,
                      style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ],
            ),

            // Subject progress label.
            colorPill(percent, pillBg, pillFg),
          ],
        ),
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
          "My Subjects",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Main content.
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // Search field.
          TextField(
            controller: searchController,
            onChanged: (value) => setState(() {}),
            decoration: iconFieldStyle("Search subjects", Icons.search),
          ),

          SizedBox(height: 14),

          // Display subjects matching the search text.
          for (int i = 0; i < visibleSubjects.length; i++)
            subjectItem(
              context,
              visibleSubjects[i]["initials"]!,
              visibleSubjects[i]["name"]!,
              subjectInfo(visibleSubjects[i]["name"]!),
              subjectProgress(
                visibleSubjects[i]["name"]!,
                visibleSubjects[i]["percent"]!,
              ),

              // Repeat colors when the list has more subjects.
              squareColors[i % squareColors.length],

              // Set the progress label background color.
              (i % squareColors.length < 2)
                  ? squareColors[i % squareColors.length]
                  : AppColors.grayMid,

              // Set the progress label text color.
              (i % squareColors.length < 2) ? Colors.white : AppColors.ink,
            ),

          SizedBox(height: 4),

          // Open Add Subject screen.
          wideButton("+ Add Subject", AppColors.primary, () {
            Navigator.pushNamed(context, "/add-subject").then((value) {
              // Refresh the subject list after returning.
              setState(() {});
            });
          }),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 1),
    );
  }
}
