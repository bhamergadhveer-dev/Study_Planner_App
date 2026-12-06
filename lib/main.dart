import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/subjects_screen.dart';
import 'screens/add_subject_screen.dart';
import 'screens/subject_details_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/add_task_screen.dart';
import 'screens/add_study_block_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/exams_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // First screen of the application
      initialRoute: "/",

      // All application screens and their route names
      routes: {
        "/": (context) => SplashScreen(),
        "/login": (context) => LoginScreen(),
        "/signup": (context) => SignupScreen(),
        "/home": (context) => HomeScreen(),
        "/subjects": (context) => SubjectsScreen(),
        "/add-subject": (context) => AddSubjectScreen(),
        "/subject-details": (context) => SubjectDetailsScreen(),
        "/tasks": (context) => TasksScreen(),
        "/add-task": (context) => AddTaskScreen(),
        "/schedule": (context) => ScheduleScreen(),
        "/exams": (context) => ExamsScreen(),
        "/profile": (context) => ProfileScreen(),
        "/add-study-block": (context) => AddStudyBlockScreen(),
      },
    );
  }
}
