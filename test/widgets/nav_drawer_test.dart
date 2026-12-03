import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

Widget placeholderPage(String label) {
  return Scaffold(
    appBar: AppBar(title: Text(label)),
    drawer: const NavDrawer(),
    body: Text('$label page'),
  );
}

void main() {
  Widget app() {
    return MaterialApp(
      initialRoute: '/',
      routes: <String, WidgetBuilder>{
        '/': (BuildContext context) => placeholderPage('Home'),
        '/basket': (BuildContext context) => placeholderPage('Basket'),
        '/settings': (BuildContext context) => placeholderPage('Settings'),
      },
    );
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }

  group('NavDrawer widget tests', () {
    testWidgets('shows title and navigation entries',
        (WidgetTester tester) async {
      await tester.pumpWidget(app());
      await openDrawer(tester);

      expect(find.text('Southsea Cinema'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(Drawer), matching: find.text('Home')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('My Basket'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('My Settings'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('close icon closes the drawer', (WidgetTester tester) async {
      await tester.pumpWidget(app());
      await openDrawer(tester);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(Drawer), findsNothing);
    });

    testWidgets('My Basket and My Settings open placeholder routes',
        (WidgetTester tester) async {
      await tester.pumpWidget(app());

      await openDrawer(tester);
      await tester.tap(find.text('My Basket'));
      await tester.pumpAndSettle();

      expect(find.text('Basket'), findsOneWidget);
      expect(find.text('Basket page'), findsOneWidget);

      Navigator.of(tester.element(find.text('Basket page'))).pop();
      await tester.pumpAndSettle();

      await openDrawer(tester);
      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Settings page'), findsOneWidget);
    });
  });
}
