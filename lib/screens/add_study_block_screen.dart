import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN: ADD STUDY BLOCK

class AddStudyBlockScreen extends StatefulWidget {
  const AddStudyBlockScreen({super.key});

  @override
  State<AddStudyBlockScreen> createState() => _AddStudyBlockScreenState();
}

class _AddStudyBlockScreenState extends State<AddStudyBlockScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController startController = TextEditingController();
  final TextEditingController endController = TextEditingController();
  Map<String, String>? editingBlock;
  bool routeLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (routeLoaded) return;
    Object? argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is Map<String, String>) {
      editingBlock = argument;
      titleController.text = argument["title"] ?? "";
      List<String> times = (argument["time"] ?? "").split("–");
      if (times.length == 2) {
        String start = times[0].trim();
        String end = times[1].trim();
        RegExpMatch? period = RegExp(
          r"(AM|PM)$",
          caseSensitive: false,
        ).firstMatch(end);
        if (period != null &&
            !RegExp(r"(AM|PM)$", caseSensitive: false).hasMatch(start)) {
          start = "$start ${period.group(1)}";
        }
        startController.text = start;
        endController.text = end;
      }
    }
    routeLoaded = true;
  }

  @override
  void dispose() {
    titleController.dispose();
    startController.dispose();
    endController.dispose();
    super.dispose();
  }

  // Create a label above each input field.
  Widget label(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
      ),
    );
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

        // Close button.
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.close),
        ),

        title: Text(
          editingBlock == null ? "Add Study Block" : "Edit Study Block",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Study block form.
      body: Form(
        key: formKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // STUDY TITLE.
            label("What will you study?"),

            TextFormField(
              controller: titleController,
              decoration: fieldStyle("e.g. Math revision"),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Enter a title";
                }

                return null;
              },
            ),

            SizedBox(height: 12),

            // START TIME.
            label("Start time"),

            TextFormField(
              controller: startController,
              decoration: iconFieldStyle("e.g. 6:00 PM", Icons.access_time),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Enter the start time";
                }
                if (timeInMinutes(value) == null) {
                  return "Enter a valid time, such as 6:00 PM";
                }

                return null;
              },
            ),

            SizedBox(height: 12),

            // END TIME.
            label("End time"),

            TextFormField(
              controller: endController,
              decoration: iconFieldStyle("e.g. 7:30 PM", Icons.access_time),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Enter the end time";
                }
                int? startMinutes = timeInMinutes(startController.text);
                int? endMinutes = timeInMinutes(value);
                if (endMinutes == null) {
                  return "Enter a valid time, such as 7:30 PM";
                }
                if (startMinutes != null && endMinutes <= startMinutes) {
                  return "End time must be later than start time";
                }

                return null;
              },
            ),

            SizedBox(height: 20),

            // SAVE STUDY BLOCK BUTTON.
            wideButton(
              editingBlock == null ? "Save Study Block" : "Update Study Block",
              AppColors.primary,
              () {
                // Check all input fields.
                if (formKey.currentState!.validate()) {
                  String start = startController.text.trim();
                  String end = endController.text.trim();

                  if (editingBlock == null) {
                    studyBlocks.add({
                      "time": "$start – $end",
                      "title": titleController.text.trim(),
                      "date": dateKey(selectedScheduleDate),
                    });
                  } else {
                    editingBlock!["time"] = "$start – $end";
                    editingBlock!["title"] = titleController.text.trim();
                  }

                  // Return to the Schedule screen.
                  Navigator.pop(
                    context,
                    editingBlock == null ? "added" : "edited",
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
