import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 3: HOME SCREEN

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Creates an upcoming task or exam card.
  Widget upcomingCard(
    BuildContext context,
    String title,
    String time,
    String tag,
    Color tagColor,
    String route,
  ) {
    return InkWell(
      onTap: () async {
        await Navigator.pushNamed(context, route);
        if (mounted) setState(() {});
      },
      child: card(
        Row(
          children: [
            // Shows the title and time.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    time,
                    style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),

            // Shows the Exam or Task label.
            colorPill(tag, tagColor, Colors.white),
          ],
        ),
      ),
    );
  }

  // Creates a subject card with a progress bar.
  Widget subjectBox(
    BuildContext context,
    Map<String, String> subject,
    Color color,
  ) {
    List<Map<String, String>> subjectTasks = tasks
        .where((task) => task["subject"] == subject["name"])
        .toList();
    int percent = subjectTasks.isEmpty
        ? int.tryParse(subject["percent"]!.replaceAll("%", "")) ?? 0
        : (subjectTasks.where((task) => task["done"] == "true").length *
                  100 /
                  subjectTasks.length)
              .round();
    String displayName = subject["name"]!;
    return InkWell(
      onTap: () async {
        Object? result = await Navigator.pushNamed(
          context,
          "/subject-details",
          arguments: subject,
        );
        if (!context.mounted) return;
        if (result == "deleted") {
          setState(() {});
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Subject deleted.")));
        }
      },
      child: card(
        Column(
          children: [
            Text(
              displayName,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            SizedBox(height: 8),
            progressBar(percent, color, AppColors.grayMid),
          ],
        ),
      ),
    );
  }

  Future<void> _openQuickAction(String route) async {
    Object? result = await Navigator.pushNamed(context, route);
    if (!mounted) return;
    setState(() {});
    if (result == "added") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            route == "/add-task" ? "Task added." : "Subject added.",
          ),
        ),
      );
    }
  }

  String _taskDueLabel(Map<String, String> task) {
    DateTime? dueDate = readDate(task["dueDate"]);
    if (dueDate == null) return "No due date";
    DateTime today = DateTime.now();
    DateTime dateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);
    DateTime todayOnly = DateTime(today.year, today.month, today.day);
    if (dateOnly == todayOnly) return "Today, ${task["dueTime"]}";
    if (dateOnly == todayOnly.add(Duration(days: 1))) return "Tomorrow";
    return "${dueDate.month}/${dueDate.day}";
  }

  @override
  Widget build(BuildContext context) {
    int pendingTasks = tasks.where((task) => task["done"] != "true").length;
    int completedTasks = tasks.where((task) => task["done"] == "true").length;
    List<Map<String, String>> todayTasks = tasks.where((task) {
      return task["dueDate"] == dateKey(DateTime.now());
    }).toList();
    int completedToday = todayTasks
        .where((task) => task["done"] == "true")
        .length;
    int progress = todayTasks.isEmpty
        ? 0
        : (completedToday * 100 / todayTasks.length).round();
    List<Map<String, String>> upcomingTasks =
        tasks.where((task) {
          DateTime? dueDate = readDate(task["dueDate"]);
          DateTime today = DateTime.now();
          return task["done"] != "true" &&
              dueDate != null &&
              !DateTime(
                dueDate.year,
                dueDate.month,
                dueDate.day,
              ).isBefore(DateTime(today.year, today.month, today.day));
        }).toList()..sort(
          (first, second) =>
              (first["dueDate"] ?? "").compareTo(second["dueDate"] ?? ""),
        );

    return Scaffold(
      backgroundColor: AppColors.gray,

      // Top navigation bar.
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,

        // Greeting and app user name.
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Hi, $userName",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            SizedBox(width: 6),
            Icon(Icons.waving_hand, color: AppColors.accent, size: 20),
          ],
        ),

        // Notification button.
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, "/exams");
            },
            icon: Icon(Icons.notifications, color: AppColors.primary),
          ),
        ],
      ),

      // Main scrollable content.
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // 1. Today's progress card.
          colorCard(
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Progress",
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                        SizedBox(height: 3),
                        Text(
                          "$completedToday of ${todayTasks.length} tasks done",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    // Progress percentage.
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white24,
                      child: Text(
                        "$progress%",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 11),

                // Progress bar.
                progressBar(progress, Colors.white, Colors.white30),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${subjects.length} subjects",
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                    Text(
                      "$pendingTasks pending",
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                    Text(
                      "$completedTasks done",
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
            AppColors.primary,
          ),

          // 2. Upcoming tasks and exams.
          sectionTitle("Upcoming"),

          if (exams.isNotEmpty)
            upcomingCard(
              context,
              exams.first["title"]!,
              exams.first["details"]!,
              "Exam",
              AppColors.accent,
              "/exams",
            ),

          if (upcomingTasks.isNotEmpty)
            upcomingCard(
              context,
              upcomingTasks.first["title"]!,
              _taskDueLabel(upcomingTasks.first),
              "Task",
              AppColors.primary,
              "/tasks",
            ),

          if (exams.isEmpty && upcomingTasks.isEmpty)
            card(
              Text(
                "No upcoming deadlines.",
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

          // 3. My subjects.
          sectionTitle("My Subjects"),

          if (subjects.isNotEmpty)
            Row(
              children: [
                for (int i = 0; i < subjects.length && i < 2; i++) ...[
                  if (i > 0) SizedBox(width: 12),
                  Expanded(
                    child: subjectBox(
                      context,
                      subjects[i],
                      i == 0 ? AppColors.primary : AppColors.accent,
                    ),
                  ),
                ],
              ],
            ),

          SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openQuickAction("/add-task"),
                  icon: Icon(Icons.add_task, size: 18),
                  label: Text("Add task"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: Size(0, 46),
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    side: BorderSide(color: AppColors.grayMid),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openQuickAction("/add-subject"),
                  icon: Icon(Icons.menu_book, size: 18),
                  label: Text("Add subject"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: Size(0, 46),
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    side: BorderSide(color: AppColors.grayMid),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 0),
    );
  }
}
