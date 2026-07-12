import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spy_circle/app/router.dart';
import 'package:spy_circle/features/game/application/game_providers.dart';

/// Builds a ProviderContainer with mocked storage. Read game providers from
/// it to drive state before or after pumping the app shell.
Future<ProviderContainer> createContainer() async {
  SharedPreferences.setMockInitialValues({});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final ProviderContainer container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

/// Pumps the app shell with real routes but a plain dark theme (no runtime
/// font fetching in tests). Uses fixed-duration pumps because several
/// widgets run looping ambient animations that never settle.
Future<void> pumpAppShell(
  WidgetTester tester,
  ProviderContainer container, {
  String initialRoute = AppRoutes.home,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData.dark(),
        initialRoute: initialRoute,
        onGenerateRoute: onGenerateRoute,
        // Prevent Flutter's default slash-stacking of initial routes, which
        // would put a SplashScreen (with its navigation timer) underneath.
        onGenerateInitialRoutes: (route) =>
            [onGenerateRoute(RouteSettings(name: route))],
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 450));
}

/// Advances time in steps so route transitions and delayed entrance
/// animations (which hold Timers) can start and finish. A replacement for
/// pumpAndSettle, which never returns here due to looping ambient
/// animations.
Future<void> pumpFrames(WidgetTester tester) async {
  await tester.pump();
  for (int i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
