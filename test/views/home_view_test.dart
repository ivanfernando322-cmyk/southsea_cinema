import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

void main() {
  setUp(() {
    rootBundle.clear();
  });

  tearDown(() {
    rootBundle.clear();
  });

  group('HomeView widget tests', () {
    testWidgets('shows loading spinner before films load',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: HomeView()),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows title, both films and Book tickets buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: HomeView()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Southsea Cinema'), findsOneWidget);
      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('The Lion King'), findsOneWidget);
      expect(find.byType(MovieCard), findsNWidgets(2));
      expect(find.text('Book tickets'), findsNWidgets(2));
    });

    testWidgets('shows load error when the movies asset cannot load',
        (WidgetTester tester) async {
      // The flutter/assets mock receives asset lookup messages. Returning null
      // makes PlatformAssetBundle fail the movies.json load, triggering the
      // HomeView catch block and error state.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler(
              'flutter/assets', (ByteData? message) async => null);

      try {
        await tester.pumpWidget(
          const MaterialApp(home: HomeView()),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Could not load the films'), findsOneWidget);
        expect(find.byType(MovieCard), findsNothing);
      } finally {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMessageHandler('flutter/assets', null);
        rootBundle.clear();
      }
    });
  });
}
