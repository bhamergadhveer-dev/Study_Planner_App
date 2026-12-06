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
      return [
        subject["name"],
        subject["code"],
        subject["creditHours"],
        subject["teacher"],
      ].any((value) => value?.toLowerCase().contains(query) ?? false);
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
    Map<String, String> subject,
    String info,
    String percent,
    Color squareColor,
    Color pillBg,
    Color pillFg,
  ) {
    String initials = subject["initials"]!;
    String name = subject["name"]!;
    return InkWell(
      onTap: () async {
        Object? result = await Navigator.pushNamed(
          context,
          "/subject-details",
          arguments: subject,
        );
        if (!context.mounted) return;
        setState(() {});
        if (result == "deleted") {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Subject deleted.")));
        }
      },
      child: card(
        Row(
          children: [
            // Subject icon and information.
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  if (subject["code"] != null)
                    Text(
                      "${subject["code"]} · ${subject["creditHours"]} Cr.Hrs",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: AppColors.inkSoft),
                    ),
                  Text(
                    info,
                    style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            // Subject progress label.
            colorPill(percent, pillBg, pillFg),
          ],
        ),
      ),
    );
  }

  Future<void> addSubject() async {
    Object? result = await Navigator.pushNamed(context, "/add-subject");
    if (!mounted) return;
    setState(() {});
    if (result == "added") {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Subject added.")));
    }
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
          if (visibleSubjects.isEmpty)
            card(
              Text(
                subjects.isEmpty
                    ? "No subjects yet. Add your first subject."
                    : "No subjects match your search.",
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

          for (int i = 0; i < visibleSubjects.length; i++)
            subjectItem(
              context,
              visibleSubjects[i],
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
          wideButton("+ Add Subject", AppColors.primary, addSubject),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 1),
    );
  }
}
