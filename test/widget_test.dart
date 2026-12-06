import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import 'package:study_planner/main.dart';
import 'package:study_planner/user_data.dart';

class FakeImagePickerPlatform extends ImagePickerPlatform {
  FakeImagePickerPlatform(this.image);

  final XFile image;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    return image;
  }
}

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
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Log Out'),
      ),
    );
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

  testWidgets('Profile edits update the signed-in account', (tester) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Alex Student');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'alex@example.com',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Alex Student'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    expect(userName, 'Alex Student');
    expect(userEmail, 'alex@example.com');
    expect(
      accounts.any(
        (account) =>
            account['name'] == 'Alex Student' &&
            account['email'] == 'alex@example.com',
      ),
      isTrue,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Log Out'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(0))
          .controller!
          .text,
      'demo@example.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'demo@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '12345678');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Demo'), findsOneWidget);
  });

  testWidgets('Profile photo can be selected and saved', (tester) async {
    resetUser();
    Uint8List imageBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/iZk9HQAAAABJRU5ErkJggg==',
    );
    ImagePickerPlatform originalPlatform = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = FakeImagePickerPlatform(
      XFile.fromData(imageBytes, mimeType: 'image/png', name: 'profile.png'),
    );
    addTearDown(() {
      ImagePickerPlatform.instance = originalPlatform;
    });

    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(userProfileImageBytes, imageBytes);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('Added tasks can be completed and filtered', (tester) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Finish SQL assignment',
    );
    await tester.tap(find.text('Human Computer Interaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Systems and Network Administration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Finish SQL assignment'));
    await tester.tap(find.text('Finish SQL assignment'));
    await tester.pumpAndSettle();

    expect(
      tasks.any(
        (task) =>
            task['title'] == 'Finish SQL assignment' &&
            task['subject'] == 'Systems and Network Administration' &&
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

  testWidgets('Tasks can be edited and deleted after confirmation', (
    tester,
  ) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Manage me');
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Manage me'));
    await tester.tap(find.text('Manage me'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Edited task');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Task'));
    await tester.pumpAndSettle();
    expect(find.text('Edited task'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tasks.any((task) => task['title'] == 'Edited task'), isFalse);
    expect(find.text('Edited task'), findsNothing);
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
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Focused review');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Study Block'));
    await tester.pumpAndSettle();
    expect(
      studyBlocks.any((block) => block['title'] == 'Focused review'),
      isTrue,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      studyBlocks.any((block) => block['title'] == 'Focused review'),
      isFalse,
    );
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

    expect(subjects, hasLength(7));
    expect(
      subjects
          .map(
            (subject) => [
              subject['code'],
              subject['creditHours'],
              subject['name'],
              subject['teacher'],
            ],
          )
          .toList(),
      [
        ['ITC-502', '3(2-1)', 'Human Computer Interaction', 'Dr. Suhni Abbasi'],
        [
          'ITC-504',
          '3(2-1)',
          'Systems and Network Administration',
          'Mr. Shahab Raheem',
        ],
        ['ITC-506', '3(2-1)', 'Web Engineering', 'Mr. Noor Nabi'],
        [
          'ITC-508',
          '3(2-1)',
          'Mobile Application Development (Section A)',
          'Mr. Rahib Talpur (Section A)',
        ],
        [
          'ITC-508',
          '3(2-1)',
          'Mobile Application Development (Section B)',
          'Visiting Faculty (Section B)',
        ],
        [
          'ITC-510',
          '3(3-0)',
          'System Integration and Architecture',
          'Dr. Kavita Tabbasum',
        ],
        [
          'ITC-512',
          '3(3-0)',
          'IT Project Management',
          'Prof. Dr. Mukhtiar Memon',
        ],
      ],
    );
    expect(tasks, isEmpty);
    expect(exams, isEmpty);

    await tester.enterText(find.byType(TextField), 'ITC-506');
    await tester.pumpAndSettle();
    expect(find.text('Human Computer Interaction'), findsNothing);
    await tester.tap(find.text('Web Engineering'));
    await tester.pumpAndSettle();
    expect(find.text('ITC-506'), findsOneWidget);
    expect(find.text('Mr. Noor Nabi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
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

  testWidgets('Subjects can be edited and deleted with related records', (
    tester,
  ) async {
    resetUser();
    await openLogin(tester);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Subjects'));
    await tester.pumpAndSettle();
    Map<String, String> subject = subjects.firstWhere(
      (item) => item['name'] == 'Human Computer Interaction',
    );
    tasks.add({
      'title': 'HCI review task',
      'subject': subject['name']!,
      'done': 'false',
      'dueDate': '',
    });
    exams.add({
      'title': 'HCI review exam',
      'subject': subject['name']!,
      'details': 'Room 1',
    });
    await tester.tap(find.text('Human Computer Interaction'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Human Computer Interaction Advanced',
    );
    await tester.tap(find.text('Save Subject'));
    await tester.pumpAndSettle();

    expect(find.text('Human Computer Interaction Advanced'), findsOneWidget);
    expect(
      tasks.any(
        (task) => task['subject'] == 'Human Computer Interaction Advanced',
      ),
      isTrue,
    );
    expect(
      exams.any(
        (exam) => exam['subject'] == 'Human Computer Interaction Advanced',
      ),
      isTrue,
    );

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      subjects.any(
        (subject) => subject['name'] == 'Human Computer Interaction Advanced',
      ),
      isFalse,
    );
    expect(
      tasks.any(
        (task) => task['subject'] == 'Human Computer Interaction Advanced',
      ),
      isFalse,
    );
    expect(
      exams.any(
        (exam) => exam['subject'] == 'Human Computer Interaction Advanced',
      ),
      isFalse,
    );
  });
}
