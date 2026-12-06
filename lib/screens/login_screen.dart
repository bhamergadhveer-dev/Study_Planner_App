import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 2: LOGIN

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final TextEditingController loginEmailController = TextEditingController(
    text: "demo@example.com",
  );
  final TextEditingController loginPasswordController = TextEditingController(
    text: "12345678",
  );

  @override
  void dispose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Form groups the input fields.
      body: Form(
        key: loginFormKey,

        // ListView allows the screen to scroll when the keyboard opens.
        child: ListView(
          padding: EdgeInsets.only(left: 22, right: 22, top: 140),
          children: [
            // Logo and welcome text.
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
                  "Welcome back",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  "Log in to continue studying",
                  style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
                ),
              ],
            ),

            SizedBox(height: 22),

            // Email field.
            TextFormField(
              controller: loginEmailController,
              decoration: fieldStyle("Email address"),
              keyboardType: TextInputType.emailAddress,

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Enter your email";
                }

                return null;
              },
            ),

            SizedBox(height: 12),

            // Password field.
            TextFormField(
              controller: loginPasswordController,
              decoration: fieldStyle("Password"),
              obscureText: true,

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Enter your password";
                }

                return null;
              },
            ),

            SizedBox(height: 10),

            // Forgot password text.
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "Forgot password?",
                  style: TextStyle(fontSize: 12, color: AppColors.primary),
                ),
              ],
            ),

            SizedBox(height: 17),

            // Login button.
            wideButton("Log In", AppColors.primary, () {
              // First, validate both input fields.
              if (loginFormKey.currentState!.validate()) {
                String email = loginEmailController.text.trim().toLowerCase();
                Map<String, String>? account;
                for (Map<String, String> savedAccount in accounts) {
                  if (savedAccount["email"]!.toLowerCase() == email &&
                      savedAccount["password"] ==
                          loginPasswordController.text) {
                    account = savedAccount;
                    break;
                  }
                }

                if (account != null) {
                  userName = account["name"]!;
                  userEmail = account["email"]!;
                  userPassword = account["password"]!;

                  // Open Home if the details are correct.
                  Navigator.pushReplacementNamed(context, "/home");
                } else {
                  // Show an error if the details do not match.
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Invalid email or password.")),
                  );
                }
              }
            }),

            SizedBox(height: 17),

            // OR divider.
            Row(
              children: [
                Expanded(child: Container(height: 1, color: AppColors.grayMid)),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 11),
                  child: Text(
                    "or",
                    style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
                  ),
                ),

                Expanded(child: Container(height: 1, color: AppColors.grayMid)),
              ],
            ),

            SizedBox(height: 17),

            // Open Signup screen.
            outlineButton("Sign Up", () {
              Navigator.pushReplacementNamed(context, "/signup");
            }),
          ],
        ),
      ),
    );
  }
}
