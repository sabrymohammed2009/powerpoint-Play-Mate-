// Supabase: player accounts (Supabase Auth) and each player's saved data (table user_state).
import 'package:supabase_flutter/supabase_flutter.dart';

const _url = 'https://auhhbdjpybwkbojopqbt.supabase.co';
// The publishable key is meant to ship inside apps; row level security on user_state
// means a signed-in player can only ever read or write their own row.
const _key = 'sb_publishable_6SqPQZwQbN3HMdyifrxdgQ_3mBZcBns';

class Cloud {
  static Future<Cloud> connect() async {
    await Supabase.initialize(url: _url, publishableKey: _key);
    return Cloud();
  }

  SupabaseClient get _db => Supabase.instance.client;

  /// The signed-in player's id, or null when signed out (or awaiting email confirmation).
  String? get userId => _db.auth.currentUser?.id;

  /// Name and age given at sign-up.
  Map<String, dynamic> get profile => _db.auth.currentUser?.userMetadata ?? const {};
  String? get email => _db.auth.currentUser?.email;

  /// Returns an error message, or null on success.
  Future<String?> signUp(String email, String password, Map<String, dynamic> profile) =>
      _guard(() => _db.auth.signUp(email: email, password: password, data: profile));

  Future<String?> signIn(String email, String password) =>
      _guard(() => _db.auth.signInWithPassword(email: email, password: password));

  Future<void> signOut() => _db.auth.signOut();

  /// The player's saved data, or null if they have none yet.
  Future<Map<String, dynamic>?> load() async {
    final row = await _db.from('user_state').select('data').eq('user_id', userId!).maybeSingle();
    return row?['data'] as Map<String, dynamic>?;
  }

  Future<void> save(Map<String, dynamic> data) => _db.from('user_state').upsert({
        'user_id': userId!,
        'data': data,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });

  Future<String?> _guard(Future<Object?> Function() call) async {
    try {
      await call();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not reach the server. Check your connection.';
    }
  }
}
