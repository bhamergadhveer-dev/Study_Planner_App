import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN: ADD SUBJECT

// Form key for validation.
final subjectFormKey = GlobalKey<FormState>();

// Controller for the subject name field.
final subjectController = TextEditingController();

class AddSubjectScreen extends StatelessWidget {
  const AddSubjectScreen({super.key});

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
            subjectController.clear();
            Navigator.pop(context);
          },
          icon: Icon(Icons.close),
        ),

        title: Text(
          "Add Subject",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Form for entering subject information.
      body: Form(
        key: subjectFormKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Subject name label.
            Padding(
              padding: EdgeInsets.only(bottom: 5),
              child: Text(
                "Subject Name",
                style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
              ),
            ),

            // Subject name input field.
            TextFormField(
              controller: subjectController,
              decoration: fieldStyle("e.g. Software Engineering"),

              // Check that the subject name is not empty.
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Enter a subject name";
                }

                return null;
              },
            ),

            SizedBox(height: 20),

            // Save subject button.
            wideButton("Save Subject", AppColors.primary, () {
              // Check the input field.
              if (subjectFormKey.currentState!.validate()) {
                // Get the subject name.
                String name = subjectController.text.trim();
                bool alreadyExists = subjects.any(
                  (subject) =>
                      subject["name"]!.toLowerCase() == name.toLowerCase(),
                );

                if (alreadyExists) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("This subject already exists.")),
                  );
                  return;
                }

                // Add the new subject to the shared list.
                subjects.add({
                  "initials": makeInitials(name),
                  "name": name,
                  "info": "0 tasks · 0 exams",
                  "percent": "0%",
                  "resource": "$name study materials",
                });

                // Clear the input field.
                subjectController.clear();

                // Return to the Subjects screen.
                Navigator.pop(context);
              }
            }),
          ],
        ),
      ),
    );
  }
}
