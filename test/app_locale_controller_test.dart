import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_peer_tutoring/core/localization/app_locale_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and persists the selected language', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppLocaleController();
    await controller.initialized;
    expect(controller.locale.languageCode, 'id');

    await controller.setLanguage('en');
    expect(controller.locale.languageCode, 'en');

    final restoredController = AppLocaleController();
    await restoredController.initialized;
    expect(restoredController.locale.languageCode, 'en');

    controller.dispose();
    restoredController.dispose();
  });

  test('rejects unsupported language codes', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppLocaleController();
    await controller.initialized;

    await expectLater(
      controller.setLanguage('fr'),
      throwsArgumentError,
    );
    expect(controller.locale.languageCode, 'id');
    controller.dispose();
  });
}
