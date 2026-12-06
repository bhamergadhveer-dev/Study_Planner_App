import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN: SIGN UP

// Form key for validation.
final signupFormKey = GlobalKey<FormState>();

// Controllers for input fields.
final nameController = TextEditingController();
final emailController = TextEditingController();
final passController = TextEditingController();
final confirmPassController = TextEditingController();

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Form groups all input fields.
      body: Form(
        key: signupFormKey,

        // ListView allows the page to scroll.
        child: ListView(
          padding: EdgeInsets.only(left: 22, right: 22, top: 90),
          children: [
            // LOGO AND HEADINGS.
            Column(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    "S",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                SizedBox(height: 11),

                Text(
                  "Create account",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  "Join StudyPlan and plan your studies",
                  style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
                ),
              ],
            ),

            SizedBox(height: 22),

            // FULL NAME.
            TextFormField(
              controller: nameController,
              decoration: fieldStyle("Full name"),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Enter your name";
                }

                return null;
              },
            ),

            SizedBox(height: 12),

            // EMAIL ADDRESS.
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: fieldStyle("Email address"),

              validator: (value) {
                if (value == null ||
                    !value.contains("@") ||
                    !value.contains(".")) {
                  return "Enter a valid email";
                }

                return null;
              },
            ),

            SizedBox(height: 12),

            // PASSWORD.
            TextFormField(
              controller: passController,
              obscureText: true,
              decoration: fieldStyle("Password (8+ characters)"),

              validator: (value) {
                if (value == null || value.length < 8) {
                  return "Use at least 8 characters";
                }

                return null;
              },
            ),

            SizedBox(height: 12),

            // CONFIRM PASSWORD.
            TextFormField(
              controller: confirmPassController,
              obscureText: true,
              decoration: fieldStyle("Confirm password"),

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Confirm your password";
                }

                if (value != passController.text) {
                  return "Passwords differ";
                }

                return null;
              },
            ),

            SizedBox(height: 20),

            // CREATE ACCOUNT BUTTON.
            wideButton("Create Account", AppColors.primary, () {
              // Validate all input fields.
              if (signupFormKey.currentState!.validate()) {
                String email = emailController.text.trim();
                bool alreadyExists = accounts.any(
                  (account) =>
                      account["email"]!.toLowerCase() == email.toLowerCase(),
                );

                if (alreadyExists) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "An account with this email already exists.",
                      ),
                    ),
                  );
                  return;
                }

                // Save the account so it can also be used from Login.
                Map<String, String> newAccount = {
                  "name": nameController.text.trim(),
                  "email": email,
                  "password": passController.text,
                };
                accounts.add(newAccount);
                userName = newAccount["name"]!;
                userEmail = newAccount["email"]!;
                userPassword = newAccount["password"]!;

                // Clear input fields.
                nameController.clear();
                emailController.clear();
                passController.clear();
                confirmPassController.clear();

                // Open Home screen.
                Navigator.pushReplacementNamed(context, "/home");
              }
            }),

            SizedBox(height: 10),

            // LOGIN LINK.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Already have an account?",
                  style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
                ),

                TextButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, "/login");
                  },

                  child: Text(
                    "Log in",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
