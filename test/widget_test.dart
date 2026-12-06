import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/main.dart';
import 'package:study_planner/user_data.dart';

void main() {
  Future<void> openLogin(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('StudyPlan'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('Splash continues to the demo login screen', (tester) async {
    await openLogin(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('demo@example.com'), findsOneWidget);
  });

  testWidgets('Signup credentials work after logout', (tester) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Taylor Student');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'taylor@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Taylor Student'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(0))
          .controller!
          .text,
      'demo@example.com',
    );
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(1))
          .controller!
          .text,
      '12345678',
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'taylor@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Taylor Student'), findsOneWidget);
  });

  testWidgets('Added tasks can be completed and filtered', (tester) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Read Chapter 4 — OS'));
    await tester.tap(find.text('Read Chapter 4 — OS'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Finish SQL assignment',
    );
    await tester.tap(find.text('Database Systems'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Operating Systems'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();

    expect(
      tasks.any(
        (task) =>
            task['title'] == 'Finish SQL assignment' &&
            task['subject'] == 'Operating Systems' &&
            task['userAdded'] == 'true',
      ),
      isTrue,
    );
    expect(find.text('Tasks & Assignments'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('My Added Tasks'), findsOneWidget);
    await tester.ensureVisible(find.text('Finish SQL assignment'));
    await tester.tap(find.text('Finish SQL assignment'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done').first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Finish SQL assignment'), findsOneWidget);
  });

  testWidgets('Study blocks validate times and refresh the schedule', (
    tester,
  ) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(OutlinedButton));
    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Evening review');
    await tester.enterText(find.byType(TextFormField).at(1), '6:30 PM');
    await tester.enterText(find.byType(TextFormField).at(2), '6:00 PM');
    await tester.tap(find.text('Save Study Block'));
    await tester.pumpAndSettle();
    expect(find.text('End time must be later than start time'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(2), '7:00 PM');
    await tester.tap(find.text('Save Study Block'));
    await tester.pumpAndSettle();
    expect(
      studyBlocks.any((block) => block['title'] == 'Evening review'),
      isTrue,
    );
    expect(find.text('Evening review'), findsOneWidget);
  });

  testWidgets('Subject search, details, and adding a subject work', (
    tester,
  ) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Subjects'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'operating');
    await tester.pumpAndSettle();
    expect(find.text('Database Systems'), findsNothing);
    await tester.tap(find.text('Operating Systems'));
    await tester.pumpAndSettle();
    expect(find.text('Read Chapter 4 — OS'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('+ Add Subject'));
    await tester.tap(find.text('+ Add Subject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Software Engineering');
    await tester.tap(find.text('Save Subject'));
    await tester.pumpAndSettle();

    expect(
      subjects.any(
        (subject) =>
            subject['name'] == 'Software Engineering' &&
            subject['initials'] == 'SE',
      ),
      isTrue,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Software Engineering'), findsOneWidget);
  });
}
