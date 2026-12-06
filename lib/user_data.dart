// All app data stays in memory while the app is running.
const String demoName = "Demo";
const String demoEmail = "demo@example.com";
const String demoPassword = "12345678";

String userName = demoName;
String userEmail = demoEmail;
String userPassword = demoPassword;

// Accounts created during this app session can also sign in later.
final List<Map<String, String>> accounts = [
  {"name": demoName, "email": demoEmail, "password": demoPassword},
];

List<Map<String, String>> subjects = _defaultSubjects();
List<Map<String, String>> tasks = _defaultTasks();
List<Map<String, String>> exams = _defaultExams();
List<Map<String, String>> studyBlocks = _defaultStudyBlocks();
DateTime selectedScheduleDate = DateTime(2026, 9, 22);

List<Map<String, String>> _defaultSubjects() {
  return [
    {
      "initials": "DB",
      "name": "Database Systems",
      "info": "6 tasks · 2 exams",
      "percent": "70%",
      "resource": "Lecture Slides — Week 5",
    },
    {
      "initials": "UX",
      "name": "UI / UX Design",
      "info": "4 tasks · 1 exam",
      "percent": "45%",
      "resource": "UI / UX study materials",
    },
    {
      "initials": "OS",
      "name": "Operating Systems",
      "info": "3 tasks · 1 exam",
      "percent": "30%",
      "resource": "Operating Systems study materials",
    },
    {
      "initials": "CN",
      "name": "Computer Networks",
      "info": "5 tasks · 0 exams",
      "percent": "15%",
      "resource": "Computer Networks study materials",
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
  DateTime today = DateTime.now();
  return [
    {
      "title": "Read Chapter 4 — OS",
      "subject": "Operating Systems",
      "priority": "Medium",
      "notes": "",
      "done": "false",
      "dueDate": dateKey(today),
      "dueTime": "6 PM",
      "userAdded": "false",
    },
    {
      "title": "Submit Lab Report",
      "subject": "Database Systems",
      "priority": "Medium",
      "notes": "",
      "done": "true",
      "dueDate": dateKey(today),
      "dueTime": "Done",
      "userAdded": "false",
    },
    {
      "title": "Wireframe Review",
      "subject": "UI / UX Design",
      "priority": "High",
      "notes": "",
      "done": "false",
      "dueDate": dateKey(today.add(Duration(days: 1))),
      "dueTime": "",
      "userAdded": "false",
    },
    {
      "title": "Practice Quiz 2",
      "subject": "Database Systems",
      "priority": "Medium",
      "notes": "",
      "done": "false",
      "dueDate": dateKey(today.add(Duration(days: 1))),
      "dueTime": "",
      "userAdded": "false",
    },
    {
      "title": "Network Topology Diagram",
      "subject": "Computer Networks",
      "priority": "Low",
      "notes": "",
      "done": "false",
      "dueDate": dateKey(today.add(Duration(days: 3))),
      "dueTime": "",
      "userAdded": "false",
    },
  ];
}

List<Map<String, String>> _defaultExams() {
  return [
    {
      "title": "Database Systems — Quiz 2",
      "subject": "Database Systems",
      "details": "Sep 23, 10:00 AM · Room 204",
      "days": "2 days",
    },
    {
      "title": "Operating Systems — Midterm",
      "subject": "Operating Systems",
      "details": "Oct 2, 9:00 AM · Room 110",
      "days": "11 days",
    },
  ];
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
  subjects = _defaultSubjects();
  tasks = _defaultTasks();
  exams = _defaultExams();
  studyBlocks = _defaultStudyBlocks();
  selectedScheduleDate = DateTime(2026, 9, 22);
}
