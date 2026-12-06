import 'dart:typed_data';

// All app data stays in memory while the app is running.
const String demoName = "Demo";
const String demoEmail = "demo@example.com";
const String demoPassword = "12345678";

String userName = demoName;
String userEmail = demoEmail;
String userPassword = demoPassword;
Uint8List? userProfileImageBytes;

// Accounts created during this app session can also sign in later.
final Map<String, String> demoAccount = {
  "name": demoName,
  "email": demoEmail,
  "password": demoPassword,
};
final List<Map<String, String>> accounts = [demoAccount];

List<Map<String, String>> subjects = _defaultSubjects();
List<Map<String, String>> tasks = _defaultTasks();
List<Map<String, String>> exams = _defaultExams();
List<Map<String, String>> studyBlocks = _defaultStudyBlocks();
DateTime selectedScheduleDate = DateTime(2026, 9, 22);

List<Map<String, String>> _defaultSubjects() {
  return [
    {
      "initials": "HC",
      "name": "Human Computer Interaction",
      "code": "ITC-502",
      "creditHours": "3(2-1)",
      "teacher": "Dr. Suhni Abbasi",
      "info": "0 tasks · 0 exams",
      "percent": "0%",
      "resource": "Human Computer Interaction study materials",
    },
    {
      "initials": "SN",
      "name": "Systems and Network Administration",
      "code": "ITC-504",
      "creditHours": "3(2-1)",
      "teacher": "Mr. Shahab Raheem",
      "info": "0 tasks · 0 exams",
      "percent": "0%",
      "resource": "Systems and Network Administration study materials",
    },
    {
      "initials": "WE",
      "name": "Web Engineering",
      "code": "ITC-506",
      "creditHours": "3(2-1)",
      "teacher": "Mr. Noor Nabi",
      "info": "0 tasks · 0 exams",
      "percent": "0%",
      "resource": "Web Engineering study materials",
    },
    {
      "initials": "MA",
      "name": "Mobile Application Development (Section A)",
      "code": "ITC-508",
      "creditHours": "3(2-1)",
      "teacher": "Mr. Rahib Talpur (Section A)",
      "info": "0 tasks · 0 exams",
      "percent": "0%",
      "resource": "Mobile Application Development study materials",
    },
    {
      "initials": "MA",
      "name": "Mobile Application Development (Section B)",
      "code": "ITC-508",
      "creditHours": "3(2-1)",
      "teacher": "Visiting Faculty (Section B)",
      "info": "0 tasks · 0 exams",
      "percent": "0%",
      "resource": "Mobile Application Development study materials",
    },
    {
      "initials": "SI",
      "name": "System Integration and Architecture",
      "code": "ITC-510",
      "creditHours": "3(3-0)",
      "teacher": "Dr. Kavita Tabbasum",
      "info": "0 tasks · 0 exams",
      "percent": "0%",
      "resource": "System Integration and Architecture study materials",
    },
    {
      "initials": "IT",
      "name": "IT Project Management",
      "code": "ITC-512",
      "creditHours": "3(3-0)",
      "teacher": "Prof. Dr. Mukhtiar Memon",
      "info": "0 tasks · 0 exams",
      "percent": "0%",
      "resource": "IT Project Management study materials",
    },
  ];
}

String dateKey(DateTime date) {
  String month = date.month.toString().padLeft(2, "0");
  String day = date.day.toString().padLeft(2, "0");
  return "${date.year}-$month-$day";
}

DateTime? readDate(String? value) {
  if (value == null || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

List<Map<String, String>> _defaultTasks() {
  return [];
}

List<Map<String, String>> _defaultExams() {
  return [];
}

List<Map<String, String>> _defaultStudyBlocks() {
  return [
    {"time": "8:00 – 9:30 AM", "title": "DB Study"},
    {"time": "11:00 – 12:00 PM", "title": "UI/UX Sketch"},
    {"time": "4:00 – 5:00 PM", "title": "Networks Reading"},
  ];
}

// Creates initials from a subject name.
String makeInitials(String name) {
  name = name.trim();
  if (name.isEmpty) return "?";

  List<String> words = name.split(" ");
  words.removeWhere((word) => word.isEmpty);
  if (words.length >= 2) {
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  String word = words[0];
  if (word.length >= 2) return word.substring(0, 2).toUpperCase();
  return word.toUpperCase();
}

// Returns minutes after midnight for 12-hour or 24-hour times.
int? timeInMinutes(String value) {
  RegExpMatch? match = RegExp(
    r"^(\d{1,2}):(\d{2})\s*(AM|PM)?$",
    caseSensitive: false,
  ).firstMatch(value.trim());
  if (match == null) return null;

  int hour = int.parse(match.group(1)!);
  int minute = int.parse(match.group(2)!);
  String? period = match.group(3)?.toUpperCase();
  if (minute > 59) return null;

  if (period != null) {
    if (hour < 1 || hour > 12) return null;
    if (period == "AM" && hour == 12) hour = 0;
    if (period == "PM" && hour != 12) hour += 12;
  } else if (hour > 23) {
    return null;
  }
  return hour * 60 + minute;
}

// Resets planner records and returns the signed-in user to the demo account.
void resetUser() {
  userName = demoName;
  userEmail = demoEmail;
  userPassword = demoPassword;
  userProfileImageBytes = null;
  demoAccount["name"] = demoName;
  demoAccount["email"] = demoEmail;
  demoAccount["password"] = demoPassword;
  subjects = _defaultSubjects();
  tasks = _defaultTasks();
  exams = _defaultExams();
  studyBlocks = _defaultStudyBlocks();
  selectedScheduleDate = DateTime(2026, 9, 22);
}
