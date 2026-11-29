import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/views/settings_screen.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('SettingsScreen widget tests', () {
    testWidgets('displays form fields, switch and save button',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Customer Profile'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(3));
      expect(find.byKey(const Key('newsletter_switch')), findsOneWidget);
      expect(find.byKey(const Key('dark_mode_switch')), findsOneWidget);

      final Switch newsletterSwitch =
          tester.widget<Switch>(find.byKey(const Key('newsletter_switch')));
      final Switch darkModeSwitch =
          tester.widget<Switch>(find.byKey(const Key('dark_mode_switch')));
      expect(newsletterSwitch.value, isFalse);
      expect(darkModeSwitch.value, isTrue);

      expect(find.text('Save Settings'), findsOneWidget);
    });

    testWidgets('toggling the switch and saving shows confirmation',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      final Finder nameField = find.widgetWithText(TextField, 'Full name');
      final Finder addressField =
          find.widgetWithText(TextField, 'Delivery address');
      final Finder emailField = find.widgetWithText(TextField, 'Email address');

      await tester.enterText(nameField, 'Alex Smith');
      await tester.enterText(addressField, '10 Elm Road, Portsmouth');
      await tester.enterText(emailField, 'alex@example.com');

      final Finder switchFinder = find.byKey(const Key('newsletter_switch'));
      expect(tester.widget<Switch>(switchFinder).value, isFalse);

      await tester.tap(switchFinder);
      await tester.pump();
      expect(tester.widget<Switch>(switchFinder).value, isTrue);

      await tester.tap(find.text('Save Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Settings saved for Alex Smith'), findsOneWidget);

      // Check the values were really saved in the (mock) store.
      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      expect(await prefs.getString(prefName), 'Alex Smith');
      expect(await prefs.getString(prefAddress), '10 Elm Road, Portsmouth');
      expect(await prefs.getString(prefEmail), 'alex@example.com');
      expect(await prefs.getBool(prefNewsletter), isTrue);

      // Remove and recreate the screen to check the values load again.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Alex Smith'), findsOneWidget);
      expect(find.text('10 Elm Road, Portsmouth'), findsOneWidget);
      expect(find.text('alex@example.com'), findsOneWidget);
      final Switch reopenedSwitch =
          tester.widget<Switch>(find.byKey(const Key('newsletter_switch')));
      expect(reopenedSwitch.value, isTrue);
    });

    testWidgets('SettingsScreen pre-fills saved settings on open',
        (WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefName: 'Sam Taylor',
        prefAddress: '5 Beach Road, Southsea',
        prefEmail: 'sam@example.com',
        prefNewsletter: true,
      });

      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Sam Taylor'), findsOneWidget);
      expect(find.text('5 Beach Road, Southsea'), findsOneWidget);
      expect(find.text('sam@example.com'), findsOneWidget);
      final Switch switchWidget =
          tester.widget<Switch>(find.byKey(const Key('newsletter_switch')));
      expect(switchWidget.value, isTrue);
    });

    testWidgets('turning dark mode off leaves newsletter switch off',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      final Finder darkModeFinder = find.byKey(const Key('dark_mode_switch'));
      await tester.tap(darkModeFinder);
      await tester.pump();

      final Switch darkModeSwitch = tester.widget<Switch>(darkModeFinder);
      final Switch newsletterSwitch =
          tester.widget<Switch>(find.byKey(const Key('newsletter_switch')));
      expect(darkModeSwitch.value, isFalse);
      expect(newsletterSwitch.value, isFalse);
    });

    testWidgets('saving settings stores dark mode as false',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dark_mode_switch')));
      await tester.pump();
      await tester.tap(find.text('Save Settings'));
      await tester.pumpAndSettle();

      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      expect(await prefs.getBool(prefDarkMode), isFalse);
    });

    testWidgets('reopening settings shows dark mode off after saving',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dark_mode_switch')));
      await tester.pump();
      await tester.tap(find.text('Save Settings'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      final Switch darkModeSwitch =
          tester.widget<Switch>(find.byKey(const Key('dark_mode_switch')));
      expect(darkModeSwitch.value, isFalse);
    });

    testWidgets('preloaded dark mode false is shown on open',
        (WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: false,
      });

      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      final Switch darkModeSwitch =
          tester.widget<Switch>(find.byKey(const Key('dark_mode_switch')));
      expect(darkModeSwitch.value, isFalse);
    });

    testWidgets('toggling dark mode does not call theme callback',
        (WidgetTester tester) async {
      int callbackCount = 0;
      await tester.pumpWidget(MaterialApp(
        home: SettingsScreen(
          onThemeModeChanged: (ThemeMode mode) {
            callbackCount++;
          },
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dark_mode_switch')));
      await tester.pump();

      expect(callbackCount, 0);
      final Switch darkModeSwitch =
          tester.widget<Switch>(find.byKey(const Key('dark_mode_switch')));
      expect(darkModeSwitch.value, isFalse);
    });

    testWidgets('saving light mode calls theme callback once',
        (WidgetTester tester) async {
      final List<ThemeMode> callbacks = <ThemeMode>[];
      await tester.pumpWidget(MaterialApp(
        home: SettingsScreen(
          onThemeModeChanged: (ThemeMode mode) {
            callbacks.add(mode);
          },
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dark_mode_switch')));
      await tester.pump();
      await tester.tap(find.text('Save Settings'));
      await tester.pumpAndSettle();

      expect(callbacks.length, 1);
      expect(callbacks.single, ThemeMode.light);
    });
  });
}
