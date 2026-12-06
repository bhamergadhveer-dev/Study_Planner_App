import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 7: ADD NEW TASK
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  // Store the selected priority.
  String selectedPriority = "High";
  String selectedSubject = subjects.isEmpty ? "" : subjects.first["name"]!;
  DateTime dueDate = DateTime.now();
  Map<String, String>? editingTask;
  bool routeLoaded = false;

  // Controllers for input fields.
  final titleController = TextEditingController();
  final notesController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (routeLoaded) return;
    Object? argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is Map<String, String>) {
      editingTask = argument;
      titleController.text = argument["title"] ?? "";
      notesController.text = argument["notes"] ?? "";
      selectedSubject = argument["subject"] ?? selectedSubject;
      selectedPriority = argument["priority"] ?? selectedPriority;
      dueDate = readDate(argument["dueDate"]) ?? DateTime.now();
    }
    routeLoaded = true;
  }

  // Create a label for each field.
  Widget label(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
      ),
    );
  }

  // Create a selection-style box.
  Widget selectBox(String text, IconData? icon, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.grayMid, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            // Show an icon if one is provided.
            icon == null
                ? SizedBox()
                : Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(icon, size: 18, color: AppColors.inkSoft),
                  ),

            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

            Icon(Icons.arrow_drop_down, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }

  String get formattedDueDate =>
      "${_monthName(dueDate.month)} ${dueDate.day}, ${dueDate.year}";

  String _monthName(int month) {
    List<String> months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }

  Future<void> chooseSubject() async {
    String? subject = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        children: [
          for (Map<String, String> item in subjects)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, item["name"]),
              child: Text(item["name"]!),
            ),
        ],
      ),
    );
    if (subject != null) {
      setState(() {
        selectedSubject = subject;
      });
    }
  }

  Future<void> chooseDueDate() async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selectedDate != null) {
      setState(() {
        dueDate = selectedDate;
      });
    }
  }

  // Create clickable priority tabs.
  Widget priorityTab(String title) {
    bool isSelected = selectedPriority == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPriority = title;
        });
      },

      child: isSelected
          ? colorPill(title, AppColors.primary, Colors.white)
          : pill(title),
    );
  }

  // Save the task.
  void saveTask() {
    if (editingTask == null) {
      tasks.add({
        "title": titleController.text.trim(),
        "subject": selectedSubject,
        "priority": selectedPriority,
        "notes": notesController.text.trim(),
        "done": "false",
        "completedOn": "",
        "dueDate": dateKey(dueDate),
        "dueTime": "",
        "userAdded": "true",
      });
    } else {
      editingTask!["title"] = titleController.text.trim();
      editingTask!["subject"] = selectedSubject;
      editingTask!["priority"] = selectedPriority;
      editingTask!["notes"] = notesController.text.trim();
      editingTask!["dueDate"] = dateKey(dueDate);
    }

    // Return to the Tasks screen.
    Navigator.pop(context, editingTask == null ? "added" : "edited");
  }

  // Dispose controllers when the screen closes.
  @override
  void dispose() {
    titleController.dispose();
    notesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Top navigation bar.
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.close),
        ),

        title: Text(
          editingTask == null ? "Add New Task" : "Edit Task",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Task input form.
      body: Form(
        key: formKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // TASK TITLE.
            label("Task Title"),

            TextFormField(
              controller: titleController,
              decoration: fieldStyle("e.g. Finish SQL assignment"),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Enter a task title";
                }
                return null;
              },
            ),

            SizedBox(height: 12),

            // SUBJECT.
            label("Subject"),

            selectBox(selectedSubject, null, chooseSubject),

            // DUE DATE.
            label("Due Date"),

            selectBox(formattedDueDate, Icons.calendar_today, chooseDueDate),

            // PRIORITY.
            label("Priority"),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                priorityTab("High"),
                priorityTab("Medium"),
                priorityTab("Low"),
              ],
            ),

            SizedBox(height: 14),

            // NOTES.
            label("Notes"),

            TextFormField(
              controller: notesController,
              maxLines: 3,
              decoration: fieldStyle("Add extra details..."),
            ),

            SizedBox(height: 14),

            // SAVE TASK BUTTON.
            wideButton(
              editingTask == null ? "Save Task" : "Update Task",
              AppColors.primary,
              () {
                if (formKey.currentState!.validate()) {
                  saveTask();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
