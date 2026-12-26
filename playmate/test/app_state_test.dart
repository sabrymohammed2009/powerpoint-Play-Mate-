import 'package:flutter_test/flutter_test.dart';
import 'package:playmate/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fake_cloud.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> start(FakeCloud cloud) async {
    final s = AppState()..cloud = cloud;
    await s.loadSettings();
    return s;
  }

  test('sign up, join, leave, and data survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final cloud = FakeCloud();
    final s = await start(cloud);

    expect(await s.signUp('Test Player', '20', 'T@x.com', 'secret1'), isNull);
    expect(s.account!.name, 'Test Player'); // profile built from the sign-up details
    await s.logout();
    expect(await s.login('t@x.com', 'wrong!!'), isNotNull);
    expect(await s.login('t@x.com', 'secret1'), isNull);

    final m = s.upcomingMatches.firstWhere((m) => m.spots > 0);
    final before = m.spots;
    expect(s.join(m.id), isNull);
    expect(m.spots, before - 1);
    expect(s.leave(m.id), 'You left the match.');
    expect(m.spots, before);
    expect(s.join(m.id), isNull);

    await Future<void>.delayed(Duration.zero); // let the cloud save finish
    final restarted = await start(cloud); // same session: stays signed in
    expect(restarted.loggedIn, isTrue);
    expect(restarted.account!.name, 'Test Player');
    expect(restarted.hasJoined(restarted.matchById(m.id)!), isTrue);
  });

  test('fixed points, thumbs up once, levels, perks keep the price', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await start(FakeCloud());
    await s.signUp('Test Player', '20', 't@x.com', 'secret1');

    final m = s.upcomingMatches.firstWhere((m) => m.spots > 0);
    s.join(m.id);
    s.finish(s.bookingFor(m.id)!.id, true);
    expect(s.points, joinPoints); // joined, not hosted

    final mate = m.players.first;
    expect(s.rate(m.id, mate), contains('+$ratingPoints'));
    expect(s.rate(m.id, mate), contains('already')); // only once
    expect(s.points, joinPoints + ratingPoints);
    expect(s.level.$1, 'Rookie');

    for (var i = 0; i < 8; i++) {
      s.friendJoined(); // 30-45 each, so at least 240 more: past the 300 needed for Regular
    }
    final rental = rewardTiers.indexWhere((r) => r.label == 'Free equipment rental');
    s.redeem(rental);
    expect(s.price, basePrice); // a perk does not discount the booking
    expect(s.lifetimePoints, greaterThanOrEqualTo(300)); // spending did not lower it
    expect(s.level.$1, 'Regular');
  });
}
