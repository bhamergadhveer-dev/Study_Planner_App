import 'package:flutter/material.dart';
import 'app_colors.dart';

// =====================================================================
//  HELPER FUNCTIONS
//  Topic 4 reuses a Row "with a function". We do the same here:
//  each function RETURNS a widget, and we call it wherever we need it.
// =====================================================================

// ---------- card: white rounded box with a soft shadow (Topic 7) ----------
Widget card(Widget child) {
  return colorCard(child, Colors.white);
}

// same box, but we choose the color
Widget colorCard(Widget child, Color color) {
  return Container(
    width: double.infinity,
    margin: EdgeInsets.only(bottom: 14), // space below the card
    padding: EdgeInsets.all(16), // space inside the card
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.grayMid.withValues(alpha: 0.7)),
      boxShadow: [
        BoxShadow(
          color: AppColors.ink.withValues(alpha: 0.05),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );
}

// ---------- pill: small rounded tag like "Exam" or "High" ----------
Widget pill(String text) {
  return colorPill(text, AppColors.grayMid, AppColors.ink); // grey pill
}

Widget colorPill(String text, Color bg, Color fg) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      text,
      style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}

// ---------- sectionTitle: bold heading above a group of cards ----------
Widget sectionTitle(String text) {
  return Padding(
    padding: EdgeInsets.only(bottom: 11),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: AppColors.ink,
      ),
    ),
  );
}

// ---------- progressBar: made from a Row of two Expanded boxes ----------
// percent = how much is filled (for example 70).
// Expanded(flex: 70) and Expanded(flex: 30) share the width 70% / 30%.
// ClipRRect (Topic 3) rounds the corners of the whole bar.
Widget progressBar(int percent, Color fill, Color track) {
  int safePercent = percent.clamp(0, 100);
  if (safePercent == 0) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Container(height: 10, color: track),
    );
  }
  if (safePercent == 100) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Container(height: 10, color: fill),
    );
  }
  return ClipRRect(
    borderRadius: BorderRadius.circular(11),
    child: Row(
      children: [
        Expanded(
          flex: safePercent,
          child: Container(height: 10, color: fill),
        ),
        Expanded(
          flex: 100 - safePercent,
          child: Container(height: 10, color: track),
        ),
      ],
    ),
  );
}

// ---------- buttons (Topic 5): full width, rounded ----------
Widget wideButton(String text, Color color, VoidCallback onTap) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: Size(0, 50),
        padding: EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

Widget outlineButton(String text, VoidCallback onTap) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: AppColors.primary,
        side: BorderSide(color: AppColors.primary),
        minimumSize: Size(0, 50),
        padding: EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

// ---------- fieldStyle: one look for every text box (Topic 6) ----------
InputDecoration fieldStyle(String hint) {
  return iconFieldStyle(hint, null); // null = no icon
}

// same box, with an icon on the left (prefixIcon, like in your notes)
InputDecoration iconFieldStyle(String hint, IconData? icon) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.inkSoft, fontSize: 13),
    // if an icon was given, show it. If not, show nothing.
    prefixIcon: icon == null ? null : Icon(icon, color: AppColors.inkSoft),
    filled: true,
    fillColor: Colors.white,
    contentPadding: EdgeInsets.all(14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.grayMid),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.primary, width: 1.5),
    ),
  );
}

Future<bool> confirmDelete(BuildContext context, String itemName) async {
  bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("Delete $itemName?"),
      content: Text("This action cannot be undone."),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: Text("Delete"),
        ),
      ],
    ),
  );
  return confirmed == true;
}

Widget recordMenu({required ValueChanged<String> onSelected}) {
  return PopupMenuButton<String>(
    tooltip: "More options",
    icon: Icon(Icons.more_vert, size: 20, color: AppColors.inkSoft),
    onSelected: onSelected,
    itemBuilder: (context) => [
      PopupMenuItem(value: "edit", child: Text("Edit")),
      PopupMenuItem(
        value: "delete",
        child: Text("Delete", style: TextStyle(color: AppColors.error)),
      ),
    ],
  );
}

// ---------- taskRow: checkbox + title + subject + a widget on the right ----------
// done = true gives a filled checkbox. "tag" can be a pill or SizedBox().
Widget taskRow(
  String title,
  String subject,
  bool done,
  Widget tag, {
  VoidCallback? onTap,
}) {
  Widget row = Padding(
    padding: EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        // the checkbox is a small Container
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: done
                ? AppColors.primary
                : Colors.transparent, // if done: green
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: AppColors.primary, width: 1.5),
          ),
        ),
        SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              Text(
                subject,
                style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
              ),
            ],
          ),
        ),
        tag,
      ],
    ),
  );
  return onTap == null ? row : InkWell(onTap: onTap, child: row);
}

// ---------- bottomBar: Home / Subjects / Schedule / Profile ----------
// active = which tab is green (0, 1, 2 or 3)
Widget bottomBar(BuildContext context, int active) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.grayMid, width: 1)),
    ),
    child: SafeArea(
      // keeps the bar above the phone's bottom edge
      top: false,
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            tabItem(context, 0, active),
            tabItem(context, 1, active),
            tabItem(context, 2, active),
            tabItem(context, 3, active),
          ],
        ),
      ),
    ),
  );
}

// One tab: a small rounded square with an icon inside, and a label under it.
Widget tabItem(BuildContext context, int index, int active) {
  List<String> names = ["Home", "Subjects", "Schedule", "Profile"];
  List<String> routes = ["/home", "/subjects", "/schedule", "/profile"];
  // one icon for each tab, in the same order as the names
  List<IconData> icons = [
    Icons.home,
    Icons.menu_book,
    Icons.calendar_month,
    Icons.person,
  ];
  bool isActive = (index == active);

  return Expanded(
    child: InkWell(
      // open that page and replace the current one (Topic 9)
      onTap: () => Navigator.pushReplacementNamed(context, routes[index]),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center, // puts the icon in the middle
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : AppColors.grayMid,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icons[index],
              size: 18,
              // active tab: white icon on green. Other tabs: grey-green icon.
              color: isActive ? Colors.white : AppColors.inkSoft,
            ),
          ),
          SizedBox(height: 3),
          Text(
            names[index],
            style: TextStyle(
              fontSize: 10,
              color: isActive ? AppColors.primary : AppColors.inkSoft,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    ),
  );
}
