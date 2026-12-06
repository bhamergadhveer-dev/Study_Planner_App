import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<int> _weeklyCompletion() {
    DateTime today = DateTime.now();
    List<int> percentages = [];
    for (int day = 6; day >= 0; day--) {
      DateTime date = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: day));
      int completed = tasks
          .where(
            (task) =>
                task["done"] == "true" && task["completedOn"] == dateKey(date),
          )
          .length;
      percentages.add(completed);
    }
    return percentages;
  }

  int _studyStreak() {
    Set<String> completionDates = {};
    for (Map<String, String> task in tasks) {
      if (task["done"] == "true" && task["completedOn"]!.isNotEmpty) {
        completionDates.add(task["completedOn"]!);
      }
    }

    DateTime date = DateTime.now();
    date = DateTime(date.year, date.month, date.day);
    if (!completionDates.contains(dateKey(date))) {
      date = date.subtract(Duration(days: 1));
    }

    int streak = 0;
    while (completionDates.contains(dateKey(date))) {
      streak++;
      date = date.subtract(Duration(days: 1));
    }
    return streak;
  }

  Future<void> _editProfile() async {
    String oldEmail = userEmail.toLowerCase();
    String updatedName = userName;
    String updatedEmail = userEmail;
    Uint8List? updatedProfileImage = userProfileImageBytes;
    GlobalKey<FormState> formKey = GlobalKey<FormState>();

    bool? saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text("Edit profile"),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _profileAvatar(52, imageBytes: updatedProfileImage),
                    SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () async {
                        Uint8List? imageBytes = await _pickProfilePhoto(
                          dialogContext,
                        );
                        if (imageBytes != null) {
                          setDialogState(() {
                            updatedProfileImage = imageBytes;
                          });
                        }
                      },
                      icon: Icon(Icons.photo_camera_outlined),
                      label: Text("Change photo"),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                TextFormField(
                  initialValue: userName,
                  decoration: fieldStyle("Full name"),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? "Enter your name"
                      : null,
                  onSaved: (value) => updatedName = value!.trim(),
                ),
                SizedBox(height: 12),
                TextFormField(
                  initialValue: userEmail,
                  keyboardType: TextInputType.emailAddress,
                  decoration: fieldStyle("Email address"),
                  validator: (value) {
                    String email = value?.trim() ?? "";
                    if (!email.contains("@") || !email.contains(".")) {
                      return "Enter a valid email";
                    }
                    bool alreadyUsed = accounts.any(
                      (account) =>
                          account["email"]!.toLowerCase() ==
                              email.toLowerCase() &&
                          account["email"]!.toLowerCase() != oldEmail,
                    );
                    if (alreadyUsed) {
                      return "Email already belongs to an account";
                    }
                    return null;
                  },
                  onSaved: (value) => updatedEmail = value!.trim(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text("Cancel"),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text("Save"),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      for (Map<String, String> account in accounts) {
        if (account["email"]!.toLowerCase() == oldEmail) {
          account["name"] = updatedName;
          account["email"] = updatedEmail;
          break;
        }
      }
      userName = updatedName;
      userEmail = updatedEmail;
      userProfileImageBytes = updatedProfileImage;
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Profile updated.")));
    }
  }

  Future<Uint8List?> _pickProfilePhoto(BuildContext context) async {
    try {
      XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (image == null) return null;
      return await image.readAsBytes();
    } on PlatformException catch (error) {
      if (!context.mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? "Could not open your photos.")),
      );
      return null;
    }
  }

  Widget _profileAvatar(double size, {Uint8List? imageBytes}) {
    Uint8List? photo = imageBytes ?? userProfileImageBytes;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
        border: Border.all(color: AppColors.accent, width: 2),
      ),
      alignment: Alignment.center,
      child: photo == null
          ? Text(
              makeInitials(userName),
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.32,
                fontWeight: FontWeight.bold,
              ),
            )
          : Image.memory(photo, width: size, height: size, fit: BoxFit.cover),
    );
  }

  Future<void> _logOut() async {
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Log out?"),
        content: Text("You can sign in again with your account details."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text("Log Out"),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    resetUser();
    Navigator.pushReplacementNamed(context, "/login");
  }

  Widget _statCard(String value, String label, Color color) {
    return Expanded(
      child: card(
        Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekBar(int completed, int maxCompleted, String label) {
    double height = maxCompleted == 0 ? 8 : 8 + 48 * completed / maxCompleted;
    bool hasCompletion = completed > 0;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: height,
            margin: EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: hasCompletion ? AppColors.primary : AppColors.grayMid,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 9, color: AppColors.inkSoft)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int completedTasks = tasks.where((task) => task["done"] == "true").length;
    List<int> week = _weeklyCompletion();
    int maxCompleted = week.fold(0, (max, count) => count > max ? count : max);
    int weekTotal = week.fold(0, (total, count) => total + count);

    return Scaffold(
      backgroundColor: AppColors.gray,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          "Profile",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _editProfile,
            tooltip: "Edit profile",
            icon: Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          card(
            Row(
              children: [
                _profileAvatar(68),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        userEmail,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          sectionTitle("Your activity"),
          Row(
            children: [
              _statCard("$completedTasks", "Tasks done", AppColors.primary),
              SizedBox(width: 8),
              _statCard("${subjects.length}", "Subjects", AppColors.accent),
              SizedBox(width: 8),
              _statCard(
                "${_studyStreak()} days",
                "Study streak",
                AppColors.primary,
              ),
            ],
          ),

          sectionTitle("Weekly task progress"),
          card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$weekTotal tasks completed in the last 7 days",
                  style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
                ),
                SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (int i = 0; i < week.length; i++)
                        _weekBar(
                          week[i],
                          maxCompleted,
                          _weekdayLabel(
                            DateTime.now()
                                .subtract(Duration(days: 6 - i))
                                .weekday,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          sectionTitle("Account information"),
          card(
            Row(
              children: [
                Icon(Icons.email_outlined, color: AppColors.accent),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Email address",
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        userEmail,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logOut,
              icon: Icon(Icons.logout),
              label: Text("Log Out"),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
                minimumSize: Size(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottomBar(context, 3),
    );
  }

  String _weekdayLabel(int weekday) {
    List<String> labels = ["M", "T", "W", "T", "F", "S", "S"];
    return labels[weekday - 1];
  }
}
