import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cloud.dart';

/// auto follows the screen shape; vertical/horizontal force a layout
/// (and lock the device orientation on phones/tablets).
enum LayoutMode { auto, vertical, horizontal }

// ===== Shared models and constants =====
const sports = ['Football', 'Basketball', 'Tennis', 'Volleyball', 'Padel', 'Badminton'];
const slotHours = [10, 13, 17, 19];
const venues = [
  'Palm Sports Club, Sheikh Zayed',
  'Nile Courts, Zamalek',
  'Downtown Arena, Cairo',
  'Riverside Pitch, Maadi',
];
const basePrice = 300; // EGP per reservation (assumption)
const matchCapacity = 5; // host + 4 players

class Reward {
  final int cost;
  final String label;
  final double off;
  const Reward(this.cost, this.label, this.off);
  bool get perk => off == 0; // a perk is shown at the venue instead of lowering the price
}

// Saved vouchers are stored by index here, so new rewards go at the end.
const rewardTiers = [
  Reward(500, '25% off your next reservation', 0.25),
  Reward(1000, '50% off your next reservation', 0.5),
  Reward(2000, 'Free reservation', 1),
  Reward(150, 'Free equipment rental', 0),
  Reward(200, 'Extra 30 minutes on a booking', 0),
  Reward(600, 'Bring a friend free', 0),
  Reward(800, 'Group coaching session', 0),
];

/// Levels by lifetime points earned (spending points never lowers your level).
const levels = [('Rookie', 0), ('Regular', 300), ('Pro', 1000), ('Captain', 2500)];
const joinPoints = 60, hostPoints = 80, ratingPoints = 5;

class Account {
  final String name, email;
  final int age;
  Account(this.name, this.age, this.email);
  Map<String, dynamic> toJson() => {'name': name, 'age': age, 'email': email};
  factory Account.fromJson(Map<String, dynamic> j) => Account(j['name'], j['age'], j['email']);
}

class GameMatch {
  final int id, capacity;
  final String sport, title, venue, host, hostEmail;
  final DateTime start;
  final List<String> players; // display names; the signed-in user is stored by email
  GameMatch(this.id, this.sport, this.title, this.venue, this.start, this.host, this.hostEmail, this.players,
      {this.capacity = matchCapacity});
  int get spots => capacity - players.length;

  Map<String, dynamic> toJson() => {
        'id': id, 'sport': sport, 'title': title, 'venue': venue, 'start': start.toIso8601String(),
        'host': host, 'hostEmail': hostEmail, 'players': players, 'capacity': capacity,
      };
  factory GameMatch.fromJson(Map<String, dynamic> j) => GameMatch(j['id'], j['sport'], j['title'], j['venue'],
      DateTime.parse(j['start']), j['host'], j['hostEmail'], List<String>.from(j['players']),
      capacity: j['capacity']);
}

class Booking {
  final int id, matchId;
  final String type; // 'host' or 'joined'
  final String sport, venue;
  final DateTime start;
  final int? price;
  bool played;
  Booking(this.id, this.matchId, this.type, this.sport, this.venue, this.start, {this.price, this.played = false});

  Map<String, dynamic> toJson() => {
        'id': id, 'matchId': matchId, 'type': type, 'sport': sport, 'venue': venue,
        'start': start.toIso8601String(), 'price': price, 'played': played,
      };
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
      j['id'], j['matchId'], j['type'], j['sport'], j['venue'], DateTime.parse(j['start']),
      price: j['price'], played: j['played']);
}

class PointsEntry {
  final String label;
  final int delta;
  final DateTime time;
  PointsEntry(this.label, this.delta, this.time);
  Map<String, dynamic> toJson() => {'label': label, 'delta': delta, 'time': time.toIso8601String()};
  factory PointsEntry.fromJson(Map<String, dynamic> j) =>
      PointsEntry(j['label'], j['delta'], DateTime.parse(j['time']));
}

class Quest {
  final String id, title;
  final int target, points;
  const Quest(this.id, this.title, this.target, this.points);
}

const quests = [
  Quest('q1', 'Play 2 matches this week', 2, 40),
  Quest('q2', 'Try 2 different sports', 2, 30),
  Quest('q3', 'Invite a friend who joins', 1, 45),
];

final appState = AppState();

class AppState extends ChangeNotifier {
  final _rnd = Random();
  int _id = 100;
  int _nextId() => ++_id;

  Account? account;
  bool loggedIn = false;
  int tab = 0;
  String sport = 'Football';
  String venue = venues.first;
  late DateTime draftDate = days.first;
  int? draftHour;
  int points = 0, played = 0, strikes = 0, referrals = 0;
  bool banned = false;
  final List<Reward> vouchers = [];
  final Set<String> claimed = {};
  final Set<String> rated = {}; // 'matchId:player' pairs you gave a thumbs up
  final List<Booking> bookings = [];
  final List<PointsEntry> history = [];
  final List<GameMatch> matches = [];

  // ----- helpers -----
  List<DateTime> get days {
    final n = DateTime.now();
    return List.generate(5, (i) => DateTime(n.year, n.month, n.day + i));
  }

  static String dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
  static String dateLabel(DateTime d) {
    const w = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${w[d.weekday - 1]} ${d.day} ${m[d.month - 1]}';
  }

  static String timeLabel(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// "Today, 6:00 PM", "Tomorrow, 10:00 AM" or "Fri 13 Dec, 7:00 PM".
  static String whenLabel(DateTime d) {
    final n = DateTime.now();
    final days = DateTime(d.year, d.month, d.day).difference(DateTime(n.year, n.month, n.day)).inDays;
    final day = days == 0 ? 'Today' : days == 1 ? 'Tomorrow' : dateLabel(d);
    return '$day, ${timeLabel(d)}';
  }

  static DateTime at(DateTime day, int hour) => DateTime(day.year, day.month, day.day, hour);

  void setTab(int i) { tab = i; notifyListeners(); }

  // ----- saving -----
  // Display settings stay on this device. The player's data is saved to their row in
  // Supabase after each change, so it follows them to any device.
  static const _themeKey = 'themeMode', _layoutKey = 'layoutMode';
  late Cloud cloud; // set in main.dart (tests use a fake)
  bool _synced = false; // true once this player's data was loaded, so we never overwrite it blindly
  String? _lastSaved; // skips the upload when only UI state (tab, sport, day) changed
  Future<void> _saving = Future.value();

  @override
  void notifyListeners() {
    super.notifyListeners();
    _persist();
  }

  Map<String, dynamic> _toJson() => {
        'nextId': _id, 'account': account?.toJson(),
        'points': points, 'played': played, 'strikes': strikes, 'referrals': referrals, 'banned': banned,
        'vouchers': vouchers.map(rewardTiers.indexOf).toList(), 'claimed': claimed.toList(),
        'rated': rated.toList(),
        'bookings': bookings.map((b) => b.toJson()).toList(),
        'matches': matches.map((m) => m.toJson()).toList(),
        'history': history.map((h) => h.toJson()).toList(),
      };

  void _fromJson(Map<String, dynamic> j) {
    _id = j['nextId'];
    account = j['account'] == null ? null : Account.fromJson(j['account']);
    points = j['points']; played = j['played']; strikes = j['strikes'];
    referrals = j['referrals']; banned = j['banned'];
    vouchers..clear()..addAll((j['vouchers'] as List).map((i) => rewardTiers[i]));
    claimed..clear()..addAll(List<String>.from(j['claimed']));
    rated..clear()..addAll(List<String>.from(j['rated'] ?? const [])); // older saves have none
    bookings..clear()..addAll((j['bookings'] as List).map((b) => Booking.fromJson(b)));
    matches..clear()..addAll((j['matches'] as List).map((m) => GameMatch.fromJson(m)));
    history..clear()..addAll((j['history'] as List).map((h) => PointsEntry.fromJson(h)));
  }

  void _persist() {
    if (!_synced || cloud.userId == null) return; // never overwrite cloud data we haven't loaded
    final data = _toJson();
    final s = jsonEncode(data);
    if (s == _lastSaved) return;
    _lastSaved = s;
    // Saves run one after another, so an older save can never land after a newer one.
    _saving = _saving.then((_) async {
      try {
        await cloud.save(data);
      } catch (e) {
        _lastSaved = null; // retry on the next change
        debugPrint('Could not save to the cloud: $e');
      }
    });
  }

  /// Restores display settings, and the player's data if they stayed signed in. Call once before runApp.
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      themeMode = ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ?? ThemeMode.system;
      layoutMode = LayoutMode.values.asNameMap()[prefs.getString(_layoutKey)] ?? LayoutMode.auto;
    } catch (e) {
      debugPrint('Could not load settings: $e');
    }
    if (matches.isEmpty) matches.addAll(_sampleMatches());
    _applyOrientation();
    if (cloud.userId != null) await _openSession(); // on failure they simply see the login screen
  }

  List<GameMatch> _sampleMatches() {
    final n = DateTime.now();
    final soon = DateTime(n.year, n.month, n.day, n.hour + 3);
    DateTime day(int d, int h) => DateTime(n.year, n.month, n.day + d, h);
    return [
      GameMatch(1, 'Football', '5-a-side', venues[0], soon, 'Omar K.', 'omar@play-mate.example',
          ['Omar K.', 'Youssef A.'], capacity: 10),
      GameMatch(2, 'Basketball', 'Pickup game', venues[2], day(1, 16), 'Mariam S.', 'mariam@play-mate.example',
          ['Mariam S.', 'Ali H.', 'Nour E.']),
      GameMatch(3, 'Tennis', 'Doubles', venues[1], day(2, 10), 'Karim M.', 'karim@play-mate.example',
          ['Karim M.', 'Salma T.', 'Hany R.'], capacity: 4),
      GameMatch(4, 'Padel', 'Beginners', venues[3], day(3, 20), 'Laila F.', 'laila@play-mate.example',
          ['Laila F.', 'Ziad T.', 'Dina A.', 'Omar K.'], capacity: 4),
      GameMatch(5, 'Volleyball', 'Beach rules', venues[3], day(4, 17), 'Hana W.', 'hana@play-mate.example',
          ['Hana W.']),
    ];
  }

  // ----- display settings -----
  ThemeMode themeMode = ThemeMode.system;
  LayoutMode layoutMode = LayoutMode.auto;

  Future<void> _save(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (e) {
      debugPrint('Could not save $key: $e');
    }
  }

  void setThemeMode(ThemeMode m) {
    themeMode = m;
    _save(_themeKey, m.name);
    notifyListeners();
  }

  void setLayoutMode(LayoutMode m) {
    layoutMode = m;
    _save(_layoutKey, m.name);
    _applyOrientation();
    notifyListeners();
  }

  void _applyOrientation() {
    SystemChrome.setPreferredOrientations(switch (layoutMode) {
      LayoutMode.auto => const [],
      LayoutMode.vertical => const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
      LayoutMode.horizontal => const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
    });
  }

  // ----- profile picture -----
  // Stored on the device per email (base64), so it survives restarts.
  Uint8List? avatar;
  String get _avatarKey => 'avatar:${account?.email ?? ''}';

  Future<void> _loadAvatar() async {
    avatar = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(_avatarKey);
      if (s != null) avatar = base64Decode(s);
    } catch (e) {
      debugPrint('Could not load profile picture: $e');
    }
    notifyListeners();
  }

  Future<void> setAvatar(Uint8List? bytes) async {
    avatar = bytes;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (bytes == null) {
        await prefs.remove(_avatarKey);
      } else {
        await prefs.setString(_avatarKey, base64Encode(bytes));
      }
    } catch (e) {
      debugPrint('Could not save profile picture: $e');
    }
  }

  String get initials {
    final parts = (account?.name ?? '').split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  // ===== MODULE 1 (Sabry): sign-up, login, profile =====
  // Accounts live in Supabase Auth (passwords never touch this app's data); see cloud.dart.
  static const confirmEmailNotice = 'Almost done: open the link we emailed you, then log in.';
  // Worded with "if" because Supabase never says whether an email has an account.
  static const resetNotice = 'If this email has an account, we sent it a link to choose a new password.';

  static String? _validateEmail(String email) =>
      RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.trim()) ? null : 'Enter a valid email address.';
  static String? _validatePassword(String pw) => pw.length < 6 ? 'Password must be at least 6 characters.' : null;

  static String? _validate(String name, int? age) {
    if (name.trim().split(RegExp(r'\s+')).length < 2) return 'Enter your full name (first and last).';
    if (age == null || age < 10 || age > 99) return 'Enter an age between 10 and 99.';
    return null;
  }

  // Returns an error message (or confirmEmailNotice), or null once signed in.
  Future<String?> signUp(String name, String ageText, String email, String pw) async {
    final age = int.tryParse(ageText.trim());
    final err = _validate(name, age) ?? _validateEmail(email) ?? _validatePassword(pw);
    if (err != null) return err;
    final cloudErr = await cloud.signUp(email.trim().toLowerCase(), pw, {'name': name.trim(), 'age': age});
    if (cloudErr != null) return cloudErr;
    if (cloud.userId == null) return confirmEmailNotice; // Supabase wants the email confirmed first
    return _openSession();
  }

  Future<String?> login(String email, String pw) async {
    final err = await cloud.signIn(email.trim().toLowerCase(), pw);
    if (err != null) return err;
    return _openSession();
  }

  /// Emails a reset link. Returns an error message, or null once sent.
  Future<String?> sendPasswordReset(String email) async =>
      _validateEmail(email) ?? await cloud.sendPasswordReset(email.trim().toLowerCase());

  /// Saves the new password after a reset link. Returns an error message, or null.
  Future<String?> setNewPassword(String pw) async {
    final err = _validatePassword(pw) ?? await cloud.setPassword(pw);
    if (err != null) return err;
    cloud.recovering = false;
    notifyListeners();
    return null;
  }

  /// Loads the signed-in player's data from the cloud. Returns an error message, or null.
  Future<String?> _openSession() async {
    try {
      final data = await cloud.load();
      _clearUserData();
      if (data != null) {
        _fromJson(data);
        _lastSaved = jsonEncode(_toJson()); // already in the cloud, no need to send it back
      } else {
        // First sign-in: build the profile from what they entered at sign-up.
        final p = cloud.profile;
        account = Account(p['name'] ?? 'New Player', p['age'] ?? 18, cloud.email ?? '');
        _lastSaved = null;
      }
      _synced = true;
      loggedIn = true;
      notifyListeners();
      _loadAvatar();
      return null;
    } catch (e) {
      debugPrint('Could not load player data: $e');
      return 'Could not load your data. Check your connection and try again.';
    }
  }

  Future<void> logout() async {
    _synced = false; // stop saving before the account changes
    loggedIn = false;
    tab = 0;
    notifyListeners();
    await cloud.signOut();
  }

  String? updateProfile(String name, String ageText) {
    final age = int.tryParse(ageText.trim());
    final err = _validate(name, age);
    if (err != null) return err;
    final a = account!;
    account = Account(name.trim(), age!, a.email);
    notifyListeners();
    return null;
  }

  /// A player's display name; the signed-in user is stored by email so renames carry over.
  String playerName(String p) => p == account?.email ? '${account!.name} (you)' : p;
  bool isMe(String p) => p == account?.email;

  // ===== MODULE 2 (Adam): sport selection and reservation =====
  void pickSport(String s) { sport = s; draftHour = null; notifyListeners(); }
  void pickDate(DateTime d) { draftDate = d; draftHour = null; notifyListeners(); }

  /// Picks a court (venue) and hour in one tap from the booking grid.
  void pickSlot(String v, int h) { venue = v; draftHour = h; notifyListeners(); }

  bool isPast(DateTime d, int hour) => at(d, hour).isBefore(DateTime.now());
  bool isTakenAt(String v, DateTime d, int hour) =>
      matches.any((m) => m.sport == sport && m.venue == v && m.start == at(d, hour));

  /// The discount voucher applied to your next booking (perks don't change the price).
  Reward? get voucher => vouchers.where((v) => !v.perk).firstOrNull;
  int get price => voucher == null ? basePrice : (basePrice * (1 - voucher!.off)).round();

  String? reserve() {
    final h = draftHour;
    if (h == null || isTakenAt(venue, draftDate, h) || isPast(draftDate, h)) return 'That slot is no longer available.';
    final paid = price;
    if (voucher != null) vouchers.remove(voucher);
    final start = at(draftDate, h);
    final a = account!;
    final m = GameMatch(_nextId(), sport, '$sport with ${a.name.split(' ').first}', venue, start, a.name, a.email,
        [a.email]);
    matches.insert(0, m);
    bookings.insert(0, Booking(_nextId(), m.id, 'host', sport, venue, start, price: paid));
    draftHour = null;
    tab = 0;
    notifyListeners();
    return null;
  }

  // ===== MODULE 3 (Hassan): find players and join a match =====
  GameMatch? matchById(int id) => matches.where((m) => m.id == id).firstOrNull;
  Booking? bookingFor(int matchId) => bookings.where((b) => b.matchId == matchId).firstOrNull;
  bool hasJoined(GameMatch m) => bookingFor(m.id) != null;
  bool isHost(GameMatch m) => m.hostEmail == account?.email;

  /// Matches still to come, soonest first.
  List<GameMatch> get upcomingMatches =>
      matches.where((m) => m.start.isAfter(DateTime.now())).toList()..sort((a, b) => a.start.compareTo(b.start));

  String? join(int matchId) {
    final m = matchById(matchId);
    if (m == null || hasJoined(m) || m.spots <= 0) return 'This match is full.';
    m.players.add(account!.email);
    bookings.insert(0, Booking(_nextId(), m.id, 'joined', m.sport, m.venue, m.start));
    notifyListeners();
    return null;
  }

  /// Leave a joined match, or cancel one you host. Played games can't be undone.
  String leave(int matchId) {
    final m = matchById(matchId);
    final b = bookingFor(matchId);
    if (m == null || b == null) return 'You are not in this match.';
    if (b.played) return 'This game is already played.';
    bookings.remove(b);
    if (isHost(m)) {
      matches.remove(m);
      notifyListeners();
      return 'Match cancelled.';
    }
    m.players.remove(account!.email);
    notifyListeners();
    return 'You left the match.';
  }

  /// Your next unplayed game, if any.
  Booking? get nextGame {
    final up = bookings.where((b) => !b.played && b.start.isAfter(DateTime.now())).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return up.firstOrNull;
  }

  // ===== MODULE 4 (Team): points, rewards, quests, guidelines =====
  int get sportsPlayed => bookings.where((b) => b.played).map((b) => b.sport).toSet().length;

  int questProgress(Quest q) {
    switch (q.id) {
      case 'q1': return played;
      case 'q2': return sportsPlayed;
      default: return referrals;
    }
  }

  void _addPoints(int p, String label) {
    points += p;
    history.insert(0, PointsEntry(label, p, DateTime.now()));
  }

  /// Points earned in total; spending never lowers it, so it drives your level.
  int get lifetimePoints => history.fold(0, (sum, h) => h.delta > 0 ? sum + h.delta : sum);
  (String, int) get level => levels.lastWhere((l) => lifetimePoints >= l.$2);
  (String, int)? get nextLevel => levels.where((l) => lifetimePoints < l.$2).firstOrNull;

  // fair == true: 60 points, 80 if you hosted (+100 on every 5th match). Otherwise a strike; 2 strikes = ban.
  String finish(int bookingId, bool fair) {
    final b = bookings.firstWhere((x) => x.id == bookingId);
    if (b.played) return 'Already completed.';
    b.played = true;
    played++;
    String msg;
    if (fair) {
      var p = b.type == 'host' ? hostPoints : joinPoints;
      if (played % 5 == 0) p += 100;
      _addPoints(p, '${b.sport} match completed');
      msg = 'Match complete. +$p points.';
    } else {
      strikes++;
      if (strikes >= 2) banned = true;
      msg = 'Violation recorded. No points earned.';
    }
    notifyListeners();
    return msg;
  }

  String? redeem(int i) {
    final r = rewardTiers[i];
    if (points < r.cost) return 'Not enough points yet.';
    _addPoints(-r.cost, 'Redeemed: ${r.label}');
    vouchers.add(r);
    notifyListeners();
    return 'Redeemed: ${r.label}';
  }

  /// Perks are shown at the venue; this removes one once it has been used.
  void useVoucher(Reward r) { vouchers.remove(r); notifyListeners(); }

  bool hasRated(int matchId, String player) => rated.contains('$matchId:$player');

  /// Thumbs up for a teammate after a played match: +5 points, once per player per match.
  String rate(int matchId, String player) {
    if (!rated.add('$matchId:$player')) return 'You already rated this player.';
    _addPoints(ratingPoints, 'Thumbs up for $player');
    notifyListeners();
    return 'Thumbs up sent. +$ratingPoints points.';
  }

  String? claim(Quest q) {
    if (claimed.contains(q.id) || questProgress(q) < q.target) return null;
    claimed.add(q.id);
    _addPoints(q.points, 'Quest: ${q.title}');
    notifyListeners();
    return 'Quest done. +${q.points} points.';
  }

  int friendJoined() {
    final p = 30 + _rnd.nextInt(16);
    referrals++;
    _addPoints(p, 'Friend joined');
    notifyListeners();
    return p;
  }

  String get inviteLink => 'https://play-mate.example/join?ref=${account!.email.hashCode}';

  void _clearUserData() {
    banned = false; tab = 0;
    points = played = strikes = referrals = 0;
    vouchers.clear(); claimed.clear(); rated.clear(); bookings.clear(); history.clear();
    matches..clear()..addAll(_sampleMatches());
  }

  /// Starts the player over (points, strikes, bookings) but keeps their account.
  void resetDemo() {
    _clearUserData();
    notifyListeners();
  }
}
