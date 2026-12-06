import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../helpers.dart';
import '../user_data.dart';

// SCREEN 8: STUDY SCHEDULE
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  // Background colors for study block tags.
  // Colors repeat after three blocks.
  List<Color> tagBg = [AppColors.primary, AppColors.accent, AppColors.grayMid];

  // Text colors for study block tags.
  List<Color> tagFg = [Colors.white, Colors.white, AppColors.ink];

  // Create one calendar cell.
  // 0 = Normal day
  // 1 = Day letter
  // 2 = Today
  // 3 = Day with a task
  Widget cell(String text, int type, DateTime? date) {
    Color bg = Colors.transparent;
    Color fg = AppColors.inkSoft;
    FontWeight weight = FontWeight.normal;

    if (type == 1) {
      fg = AppColors.ink;
      weight = FontWeight.bold;
    }

    if (type == 2) {
      bg = AppColors.primary;
      fg = Colors.white;
      weight = FontWeight.bold;
    }

    if (type == 3) {
      bg = AppColors.accentLight;
      fg = AppColors.accent;
      weight = FontWeight.bold;
    }

    return Expanded(
      child: InkWell(
        onTap: date == null
            ? null
            : () {
                setState(() {
                  selectedScheduleDate = date;
                });
              },
        child: Container(
          margin: EdgeInsets.all(3),
          padding: EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            text,
            style: TextStyle(fontSize: 12, color: fg, fontWeight: weight),
          ),
        ),
      ),
    );
  }

  String _monthName(int month) {
    List<String> months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];
    return months[month - 1];
  }

  String _weekdayName(int weekday) {
    List<String> weekdays = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];
    return weekdays[weekday - 1];
  }

  void _changeMonth(int amount) {
    setState(() {
      DateTime nextMonth = DateTime(
        selectedScheduleDate.year,
        selectedScheduleDate.month + amount,
        1,
      );
      int day = selectedScheduleDate.day;
      int lastDay = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
      selectedScheduleDate = DateTime(
        nextMonth.year,
        nextMonth.month,
        day > lastDay ? lastDay : day,
      );
    });
  }

  Future<void> addStudyBlock() async {
    Object? result = await Navigator.pushNamed(context, "/add-study-block");
    if (!mounted) return;
    setState(() {});
    if (result == "added") {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Study block added.")));
    }
  }

  Future<void> _handleBlockAction(
    Map<String, String> block,
    String action,
  ) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (action == "edit") {
      Object? result = await Navigator.pushNamed(
        context,
        "/add-study-block",
        arguments: block,
      );
      if (!mounted) return;
      setState(() {});
      if (result == "edited") {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Study block updated.")));
      }
      return;
    }

    String title = block["title"]!;
    if (!await confirmDelete(context, "study block '$title'") || !mounted) {
      return;
    }
    setState(() {
      studyBlocks.remove(block);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Study block deleted.")));
  }

  // Create one study block card.
  Widget studyBlock(Map<String, String> block, int index) {
    return card(
      Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(right: 48),
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      block["time"]!,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: AppColors.ink),
                    ),
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: colorPill(
                        block["title"]!,
                        tagBg[index % tagBg.length],
                        tagFg[index % tagFg.length],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: recordMenu(
              onSelected: (action) => _handleBlockAction(block, action),
            ),
          ),
        ],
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
          "Study Schedule",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Main screen content.
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // CALENDAR CARD.
          card(
            Column(
              children: [
                // Month and navigation icons.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${_monthName(selectedScheduleDate.month)} ${selectedScheduleDate.year}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _changeMonth(-1),
                          child: Icon(
                            Icons.chevron_left,
                            color: AppColors.primary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _changeMonth(1),
                          child: Icon(
                            Icons.chevron_right,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 11),

                // ROW 1: DAY LETTERS.
                Row(
                  children: [
                    cell("S", 1, null),
                    cell("M", 1, null),
                    cell("T", 1, null),
                    cell("W", 1, null),
                    cell("T", 1, null),
                    cell("F", 1, null),
                    cell("S", 1, null),
                  ],
                ),

                // ROW 2: DAYS 14 TO 20.
                Row(
                  children: [
                    for (int day = 14; day <= 20; day++)
                      cell(
                        "$day",
                        _dayType(day),
                        DateTime(
                          selectedScheduleDate.year,
                          selectedScheduleDate.month,
                          day,
                        ),
                      ),
                  ],
                ),

                // ROW 3: DAYS 21 TO 27.
                Row(
                  children: [
                    for (int day = 21; day <= 27; day++)
                      cell(
                        "$day",
                        _dayType(day),
                        DateTime(
                          selectedScheduleDate.year,
                          selectedScheduleDate.month,
                          day,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // SELECTED DAY.
          sectionTitle(
            "${_weekdayName(selectedScheduleDate.weekday).substring(0, 3)}, "
            "${_monthName(selectedScheduleDate.month).substring(0, 3)} "
            "${selectedScheduleDate.day}",
          ),

          // DISPLAY STUDY BLOCKS FOR THE SELECTED DAY.
          for (int i = 0; i < studyBlocks.length; i++)
            if (studyBlocks[i]["date"] == null ||
                studyBlocks[i]["date"] == dateKey(selectedScheduleDate))
              studyBlock(studyBlocks[i], i),

          if (!studyBlocks.any(
            (block) =>
                block["date"] == null ||
                block["date"] == dateKey(selectedScheduleDate),
          ))
            card(
              Text(
                "No study blocks for this day yet.",
                style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),

          SizedBox(height: 2),

          // ADD STUDY BLOCK BUTTON.
          outlineButton("+ Add Study Block", addStudyBlock),
        ],
      ),

      // Bottom navigation bar.
      bottomNavigationBar: bottomBar(context, 2),
    );
  }

  int _dayType(int day) {
    if (day == selectedScheduleDate.day) return 2;
    DateTime date = DateTime(
      selectedScheduleDate.year,
      selectedScheduleDate.month,
      day,
    );
    bool hasTask = tasks.any((task) => task["dueDate"] == dateKey(date));
    return hasTask ? 3 : 0;
  }
}
