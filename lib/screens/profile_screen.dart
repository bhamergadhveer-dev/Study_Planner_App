import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 10: PROFILE
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Create one bar for the weekly study chart.
  Widget bar(double height, Color color) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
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
          "Profile",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Main profile content.
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // USER PROFILE INFORMATION.
          Column(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.primary,
                child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : "?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 11),

              Text(
                userName,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),

              SizedBox(height: 2),

              Text(
                userEmail,
                style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
              ),
            ],
          ),

          SizedBox(height: 17),

          // WEEKLY GOAL AND DAY STREAK.
          Row(
            children: [
              // Weekly goal card.
              Expanded(
                child: card(
                  Column(
                    children: [
                      Text(
                        "82%",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),

                      Text(
                        "Weekly Goal",
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: 12),

              // Day streak card.
              Expanded(
                child: card(
                  Column(
                    children: [
                      Text(
                        "14",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),

                      Text(
                        "Day Streak",
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // WEEKLY STUDY HOURS CHART.
          sectionTitle("Weekly Study Hours"),

          card(
            SizedBox(
              height: 80,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  bar(32, AppColors.grayMid),
                  bar(56, AppColors.primary),
                  bar(44, AppColors.grayMid),
                  bar(68, AppColors.accent),
                  bar(28, AppColors.grayMid),
                  bar(48, AppColors.primary),
                  bar(16, AppColors.grayMid),
                ],
              ),
            ),
          ),

          // LOGOUT BUTTON.
          InkWell(
            onTap: () {
              // Clear the user's data.
              resetUser();

              // Return to the Login screen.
              Navigator.pushReplacementNamed(context, "/login");
            },

            child: card(
              Row(
                children: [
                  Icon(Icons.logout, color: AppColors.inkSoft),

                  SizedBox(width: 12),

                  Expanded(
                    child: Text("Log Out", style: TextStyle(fontSize: 13)),
                  ),

                  Icon(Icons.chevron_right, color: AppColors.inkSoft),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 3),
    );
  }
}
