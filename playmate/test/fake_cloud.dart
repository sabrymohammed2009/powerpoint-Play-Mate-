import 'dart:convert';
import 'package:playmate/cloud.dart';

/// In-memory stand-in for Supabase, so tests run offline and fast.
class FakeCloud extends Cloud {
  final _users = <String, ({String password, Map<String, dynamic> profile, String id})>{};
  final _rows = <String, Map<String, dynamic>>{};
  String? _signedIn; // email

  @override
  String? get userId => _users[_signedIn]?.id;
  @override
  Map<String, dynamic> get profile => _users[_signedIn]?.profile ?? const {};
  @override
  String? get email => _signedIn;

  @override
  Future<String?> signUp(String email, String password, Map<String, dynamic> profile) async {
    if (_users.containsKey(email)) return 'User already registered';
    _users[email] = (password: password, profile: profile, id: 'user-${_users.length}');
    _signedIn = email;
    return null;
  }

  @override
  Future<String?> signIn(String email, String password) async {
    if (_users[email]?.password != password) return 'Invalid login credentials';
    _signedIn = email;
    return null;
  }

  @override
  Future<String?> sendPasswordReset(String email) async => null;

  @override
  Future<String?> setPassword(String password) async {
    final u = _users[_signedIn]!;
    _users[_signedIn!] = (password: password, profile: u.profile, id: u.id);
    return null;
  }

  @override
  Future<void> signOut() async => _signedIn = null;

  @override
  Future<Map<String, dynamic>?> load() async => _rows[userId!];

  // Round-trip through JSON, like the real database does.
  @override
  Future<void> save(Map<String, dynamic> data) async => _rows[userId!] = jsonDecode(jsonEncode(data));
}
