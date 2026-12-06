import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 6: TASKS & ASSIGNMENTS
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  // Currently selected filter.
  String selectedTab = "All";

  // Open Add Task screen.
  // Refresh this screen when returning.
  void openAddTask() async {
    await Navigator.pushNamed(context, "/add-task");

    setState(() {});
  }

  bool _isOverdue(Map<String, String> task) {
    DateTime? dueDate = readDate(task["dueDate"]);
    if (dueDate == null || task["done"] == "true") return false;
    DateTime today = DateTime.now();
    return DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    ).isBefore(DateTime(today.year, today.month, today.day));
  }

  bool _matchesFilter(Map<String, String> task) {
    if (selectedTab == "All") return true;
    if (selectedTab == "Pending") {
      return task["done"] != "true" && !_isOverdue(task);
    }
    if (selectedTab == "Done") return task["done"] == "true";
    return _isOverdue(task);
  }

  List<Map<String, String>> _tasksForGroup(String group) {
    return tasks.where((task) {
      if (task["userAdded"] == "true" || !_matchesFilter(task)) return false;
      DateTime? dueDate = readDate(task["dueDate"]);
      if (group == "Overdue") return _isOverdue(task);
      if (dueDate == null) return group == "This Week";
      DateTime today = DateTime.now();
      DateTime dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
      DateTime todayOnly = DateTime(today.year, today.month, today.day);
      if (group == "Today") return dueDay == todayOnly;
      if (group == "Tomorrow") {
        return dueDay == todayOnly.add(Duration(days: 1));
      }
      if (group == "This Week") {
        return dueDay.isAfter(todayOnly.add(Duration(days: 1))) &&
            !dueDay.isAfter(todayOnly.add(Duration(days: 7)));
      }
      return false;
    }).toList();
  }

  List<Map<String, String>> get _userTasks {
    return tasks
        .where((task) => task["userAdded"] == "true" && _matchesFilter(task))
        .toList();
  }

  Widget _taskCard(Map<String, String> task) {
    String tag = task["done"] == "true"
        ? "Done"
        : task["dueTime"]!.isNotEmpty
        ? task["dueTime"]!
        : task["priority"] == "Medium"
        ? "Med"
        : task["priority"]!;
    return card(
      taskRow(
        task["title"]!,
        task["subject"]!,
        task["done"] == "true",
        pill(tag),
        onTap: () {
          setState(() {
            task["done"] = task["done"] == "true" ? "false" : "true";
          });
        },
      ),
    );
  }

  // Create filter tabs.
  Widget filterTab(String title) {
    bool isSelected = selectedTab == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = title;
        });
      },

      child: isSelected
          ? colorPill(title, AppColors.primary, Colors.white)
          : pill(title),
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
          "Tasks & Assignments",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),

        // Add task button.
        actions: [IconButton(onPressed: openAddTask, icon: Icon(Icons.add))],
      ),

      // Main screen content.
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // FILTER TABS.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              filterTab("All"),
              filterTab("Pending"),
              filterTab("Done"),
              filterTab("Overdue"),
            ],
          ),

          SizedBox(height: 14),

          for (String group in ["Today", "Tomorrow", "This Week"])
            if (selectedTab != "Overdue" &&
                _tasksForGroup(group).isNotEmpty) ...[
              sectionTitle(group),
              if (group == "Tomorrow")
                card(
                  Column(
                    children: [
                      for (
                        int i = 0;
                        i < _tasksForGroup(group).length;
                        i++
                      ) ...[
                        if (i > 0)
                          Divider(color: AppColors.grayMid, height: 22),
                        taskRow(
                          _tasksForGroup(group)[i]["title"]!,
                          _tasksForGroup(group)[i]["subject"]!,
                          _tasksForGroup(group)[i]["done"] == "true",
                          pill(
                            _tasksForGroup(group)[i]["priority"] == "Medium"
                                ? "Med"
                                : _tasksForGroup(group)[i]["priority"]!,
                          ),
                          onTap: () {
                            setState(() {
                              Map<String, String> task = _tasksForGroup(
                                group,
                              )[i];
                              task["done"] = task["done"] == "true"
                                  ? "false"
                                  : "true";
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                )
              else
                for (Map<String, String> task in _tasksForGroup(group))
                  _taskCard(task),
            ],

          if (_userTasks.isNotEmpty) ...[
            sectionTitle("My Added Tasks"),
            for (Map<String, String> task in _userTasks) _taskCard(task),
          ],

          if (selectedTab == "Overdue" &&
              _tasksForGroup("Overdue").isEmpty &&
              _userTasks.isEmpty)
            card(
              Text(
                "No overdue tasks",
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

          if (selectedTab == "Overdue")
            for (Map<String, String> task in _tasksForGroup("Overdue"))
              _taskCard(task),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 2),
    );
  }
}
