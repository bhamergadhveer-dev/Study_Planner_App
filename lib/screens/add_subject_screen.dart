import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN: ADD SUBJECT

// Form key for validation.
final subjectFormKey = GlobalKey<FormState>();

// Controller for the subject name field.
final subjectController = TextEditingController();

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController subjectController = TextEditingController();
  Map<String, String>? editingSubject;
  bool routeLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (routeLoaded) return;
    Object? argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is Map<String, String>) {
      editingSubject = argument;
      subjectController.text = argument["name"]!;
    }
    routeLoaded = true;
  }

  @override
  void dispose() {
    subjectController.dispose();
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

        // Close button.
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.close),
        ),

        title: Text(
          editingSubject == null ? "Add Subject" : "Edit Subject",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Form for entering subject information.
      body: Form(
        key: formKey,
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
              if (formKey.currentState!.validate()) {
                // Get the subject name.
                String name = subjectController.text.trim();
                bool alreadyExists = subjects.any(
                  (subject) =>
                      !identical(subject, editingSubject) &&
                      subject["name"]!.toLowerCase() == name.toLowerCase(),
                );

                if (alreadyExists) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("This subject already exists.")),
                  );
                  return;
                }

                if (editingSubject == null) {
                  subjects.add({
                    "initials": makeInitials(name),
                    "name": name,
                    "info": "0 tasks · 0 exams",
                    "percent": "0%",
                    "resource": "$name study materials",
                  });
                  Navigator.pop(context, "added");
                } else {
                  String oldName = editingSubject!["name"]!;
                  editingSubject!["name"] = name;
                  editingSubject!["initials"] = makeInitials(name);
                  if (editingSubject!["resource"] ==
                      "$oldName study materials") {
                    editingSubject!["resource"] = "$name study materials";
                  }
                  for (Map<String, String> task in tasks) {
                    if (task["subject"] == oldName) task["subject"] = name;
                  }
                  for (Map<String, String> exam in exams) {
                    if (exam["subject"] == oldName) exam["subject"] = name;
                  }
                  Navigator.pop(context, "edited");
                }
              }
            }),
          ],
        ),
      ),
    );
  }
}
