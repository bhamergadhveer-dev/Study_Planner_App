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
  Future<void> openAddTask() async {
    Object? result = await Navigator.pushNamed(context, "/add-task");
    if (!mounted) return;
    setState(() {});
    if (result == "added" || result == "edited") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result == "added" ? "Task added." : "Task updated."),
        ),
      );
    }
  }

  Future<void> _handleTaskAction(
    Map<String, String> task,
    String action,
  ) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (action == "edit") {
      Object? result = await Navigator.pushNamed(
        context,
        "/add-task",
        arguments: task,
      );
      if (!mounted) return;
      setState(() {});
      if (result == "edited") {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Task updated.")));
      }
      return;
    }

    if (!await confirmDelete(context, "task '${task["title"]}'") || !mounted) {
      return;
    }
    setState(() {
      tasks.remove(task);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Task deleted.")));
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
    return card(_taskRowWithActions(task, pill(tag)));
  }

  Widget _taskRowWithActions(Map<String, String> task, Widget tag) {
    return Row(
      children: [
        Expanded(
          child: taskRow(
            task["title"]!,
            task["subject"]!,
            task["done"] == "true",
            tag,
            onTap: () {
              setState(() {
                bool wasDone = task["done"] == "true";
                task["done"] = wasDone ? "false" : "true";
                task["completedOn"] = wasDone ? "" : dateKey(DateTime.now());
              });
            },
          ),
        ),
        recordMenu(onSelected: (action) => _handleTaskAction(task, action)),
      ],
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

          if (selectedTab != "Overdue" &&
              !tasks.any((task) => _matchesFilter(task)))
            card(
              Text(
                selectedTab == "Done"
                    ? "No completed tasks yet."
                    : "No tasks here yet. Add a task to get started.",
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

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
                        _taskRowWithActions(
                          _tasksForGroup(group)[i],
                          pill(
                            _tasksForGroup(group)[i]["priority"] == "Medium"
                                ? "Med"
                                : _tasksForGroup(group)[i]["priority"]!,
                          ),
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
