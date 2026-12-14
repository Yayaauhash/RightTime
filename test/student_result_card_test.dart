import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_peer_tutoring/core/localization/app_locale_controller.dart';
import 'package:campus_peer_tutoring/core/widgets/student_result_card.dart';
import 'package:campus_peer_tutoring/models/student_profile.dart';

void main() {
  testWidgets('student actions invoke their callbacks', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final localeController = AppLocaleController();
    await localeController.initialized;
    var messages = 0;
    var requests = 0;
    const profile = StudentProfile(
      uid: 'student-2',
      displayName: 'Sam Lee',
      university: 'North Campus',
      subjectsToTeach: ['Calculus'],
    );

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: localeController,
      child: MaterialApp(
        home: Scaffold(
          body: StudentResultCard(
            profile: profile,
            onMessage: () => messages++,
            onRequest: () => requests++,
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Hubungi'));
    await tester.tap(find.text('Ajukan sesi'));
    expect(messages, 1);
    expect(requests, 1);
    localeController.dispose();
  });
}
