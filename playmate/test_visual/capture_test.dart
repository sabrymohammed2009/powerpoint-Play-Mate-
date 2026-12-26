// Renders every main screen to PNGs in .impeccable/review/ for design review.
// Run: flutter test test_visual --update-goldens
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playmate/app_state.dart';
import 'package:playmate/main.dart';
import 'package:playmate/screens/match_details_screen.dart';
import 'package:playmate/widgets/common.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../test/fake_cloud.dart';

const _fonts = r'C:\src\flutter\bin\cache\artifacts\material_fonts';

Future<void> _loadFonts() async {
  Future<ByteData> f(String name) async => ByteData.sublistView(await File('$_fonts\\$name').readAsBytes());
  // Real apps fall back to the platform face (Roboto); tests fall back to 'FlutterTest' boxes.
  for (final family in ['Roboto', 'FlutterTest', 'Ahem', '']) {
    final loader = FontLoader(family);
    for (final n in ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf', 'roboto-black.ttf']) {
      loader.addFont(f(n));
    }
    await loader.load();
  }
  await (FontLoader('MaterialIcons')..addFont(f('materialicons-regular.otf'))).load();
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('../.impeccable/review/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  Future<void> setUpApp(WidgetTester tester, Size size, {ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    appState.cloud = FakeCloud();
    await appState.loadSettings();
    await appState.logout();
    appState.setThemeMode(mode);
    await tester.pumpWidget(const PlayMateApp());
    await tester.pumpAndSettle();
  }

  Future<void> seedData() async {
    await appState.signUp('Sara Hassan', '21', 'sara@example.com', 'secret1');
    final m = appState.upcomingMatches.firstWhere((m) => m.spots > 0);
    appState.join(m.id);
    appState.pickDate(appState.days[1]);
    appState.pickSlot(venues[1], slotHours[2]);
    appState.reserve();
    appState.finish(appState.bookings.last.id, true);
    appState.friendJoined();
    appState.pickDate(appState.days[2]);
    appState.pickSlot(venues[0], slotHours[1]);
  }

  testWidgets('phone light', (tester) async {
    await setUpApp(tester, const Size(390, 844));
    await _shot(tester, 'phone-auth');
    await seedData();
    for (final (i, n) in ['home', 'matches', 'book', 'rewards', 'profile'].indexed) {
      appState.setTab(i);
      await _shot(tester, 'phone-$n');
    }
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(builder: (_) => MatchDetailsScreen(appState.bookings.first.matchId)));
    await _shot(tester, 'phone-details');
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    showBookingConfirmation(tester.element(find.byType(Scaffold).first), appState.bookings.first);
    await _shot(tester, 'phone-confirm');
  });

  testWidgets('phone dark', (tester) async {
    await setUpApp(tester, const Size(390, 844), mode: ThemeMode.dark);
    await seedData();
    appState.setTab(0);
    await _shot(tester, 'phone-dark-home');
    appState.setTab(2);
    await _shot(tester, 'phone-dark-book');
  });

  testWidgets('landscape', (tester) async {
    await setUpApp(tester, const Size(1280, 800));
    await seedData();
    appState.setTab(0);
    await _shot(tester, 'wide-home');
    appState.setTab(2);
    await _shot(tester, 'wide-book');
  });
}
