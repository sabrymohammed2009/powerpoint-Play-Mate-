import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playmate/app_state.dart';
import 'package:playmate/main.dart';
import 'package:playmate/screens/auth_profile_screens.dart';
import 'package:playmate/screens/match_details_screen.dart';
import 'package:playmate/theme.dart';
import 'package:playmate/widgets/common.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fake_cloud.dart';

/// Opens every screen in portrait and landscape; fails on any crash or layout overflow.
void main() {
  test('text colours are opposite to their backgrounds in both themes', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
    }

    for (final cs in [AppTheme.light().colorScheme, AppTheme.dark().colorScheme]) {
      for (final (bg, fg) in [
        (cs.surface, cs.onSurface), (cs.primary, cs.onPrimary), (cs.primaryContainer, cs.onPrimaryContainer),
        (cs.secondaryContainer, cs.onSecondaryContainer), (cs.tertiaryContainer, cs.onTertiaryContainer),
        (cs.errorContainer, cs.onErrorContainer), (cs.inverseSurface, cs.onInverseSurface),
      ]) {
        expect(contrast(bg, fg), greaterThanOrEqualTo(4.5), reason: '$fg on $bg');
      }
    }
  });

  for (final size in const [Size(390, 844), Size(1280, 720)]) {
    testWidgets('all screens render at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      appState.cloud = FakeCloud();
      await appState.loadSettings();
      await appState.logout();

      await tester.pumpWidget(const PlayMateApp());
      await tester.pumpAndSettle();
      expect(find.text('Create account'), findsOneWidget);

      await appState.signUp('Test Player', '20', 't@x.com', 'secret1');
      await tester.pumpAndSettle();

      // Book a match so lists, reminder and details have content.
      appState.pickDate(appState.days[1]);
      appState.pickSlot(appState.venue, slotHours.first);
      expect(appState.reserve(), isNull);
      appState.join(appState.upcomingMatches.firstWhere((m) => m.spots > 0 && !appState.hasJoined(m)).id);
      appState.finish(appState.bookings.last.id, true);

      for (var tab = 0; tab < 5; tab++) {
        appState.setTab(tab);
        await tester.pumpAndSettle();
      }

      // Match details for a hosted and a joined match.
      for (final b in appState.bookings) {
        tester.state<NavigatorState>(find.byType(Navigator)).push(
            MaterialPageRoute<void>(builder: (_) => MatchDetailsScreen(b.matchId)));
        await tester.pumpAndSettle();
        expect(find.text('Players'), findsOneWidget);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();
      }

      // Booking confirmation popup (email not configured, so the fallback shows).
      showBookingConfirmation(tester.element(find.byType(Scaffold).first), appState.bookings.first);
      await tester.pumpAndSettle();
      expect(find.text('Send it from my email app'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Edit profile dialog.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const PlayMateApp());
      appState.setTab(4);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit profile'));
      await tester.pumpAndSettle();
      expect(find.text('Edit profile'), findsOneWidget);
    });
  }

  testWidgets('forgot password: ask for a link, then choose a new password', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final cloud = FakeCloud();
    appState.cloud = cloud;
    await appState.loadSettings();
    await appState.logout();
    await appState.signUp('Test Player', '20', 't@x.com', 'secret1');
    await appState.logout();

    await tester.pumpWidget(const PlayMateApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Already a member? Log in'));
    await tester.tap(find.text('Already a member? Log in'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Email address'), 't@x.com');
    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text(AppState.resetNotice), findsOneWidget);

    // Opening the emailed link signs the player in and asks for a new password.
    await cloud.signIn('t@x.com', 'secret1');
    cloud.recovering = true;
    await appState.loadSettings();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const PlayMateApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'short');
    await tester.tap(find.text('Save password'));
    await tester.pumpAndSettle();
    expect(find.text('Password must be at least 6 characters.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'secret2');
    await tester.tap(find.text('Save password'));
    await tester.pumpAndSettle();
    expect(find.byType(NewPasswordScreen), findsNothing);

    await appState.logout();
    expect(await appState.login('t@x.com', 'secret1'), isNotNull);
    expect(await appState.login('t@x.com', 'secret2'), isNull);
  });
}
