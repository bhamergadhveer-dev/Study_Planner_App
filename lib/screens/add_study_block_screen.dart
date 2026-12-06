import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN: ADD STUDY BLOCK

// Form key for validation.
final blockFormKey = GlobalKey<FormState>();

// Controllers for the input fields.
final blockTitleController = TextEditingController();
final startController = TextEditingController();
final endController = TextEditingController();

class AddStudyBlockScreen extends StatelessWidget {
  const AddStudyBlockScreen({super.key});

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

  // Clear all three input fields.
  void clearBoxes() {
    blockTitleController.clear();
    startController.clear();
    endController.clear();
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
            clearBoxes();
            Navigator.pop(context);
          },
          icon: Icon(Icons.close),
        ),

        title: Text(
          "Add Study Block",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Study block form.
      body: Form(
        key: blockFormKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // STUDY TITLE.
            label("What will you study?"),

            TextFormField(
              controller: blockTitleController,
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
            wideButton("Save Study Block", AppColors.primary, () {
              // Check all input fields.
              if (blockFormKey.currentState!.validate()) {
                String start = startController.text.trim();
                String end = endController.text.trim();

                // Add the new study block to the shared list.
                studyBlocks.add({
                  "time": "$start – $end",
                  "title": blockTitleController.text.trim(),
                  "date": dateKey(selectedScheduleDate),
                });

                // Clear all input fields.
                clearBoxes();

                // Return to the Schedule screen.
                Navigator.pop(context);
              }
            }),
          ],
        ),
      ),
    );
  }
}
