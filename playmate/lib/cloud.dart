// Supabase: player accounts (Supabase Auth) and each player's saved data (table user_state).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

const _url = 'https://auhhbdjpybwkbojopqbt.supabase.co';
// The publishable key is meant to ship inside apps; row level security on user_state
// means a signed-in player can only ever read or write their own row.
const _key = 'sb_publishable_6SqPQZwQbN3HMdyifrxdgQ_3mBZcBns';

class Cloud {
  static Future<Cloud> connect() async {
    final link = Uri.base.fragment; // read first: initialize() signs in from an emailed link, then clears it
    await Supabase.initialize(
      url: _url,
      publishableKey: _key,
      // Implicit, so an emailed link also works in a different browser from the one that asked for it.
      authOptions: const FlutterAuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    final cloud = Cloud();
    return cloud
      ..recovering = link.contains('type=recovery') && cloud.userId != null
      ..linkFailed = link.contains('error_code=');
  }

  /// Opened from a password reset link: the player must choose a new password.
  bool recovering = false;

  /// Opened from an emailed link that has expired or was already used.
  bool linkFailed = false;

  SupabaseClient get _db => Supabase.instance.client;

  /// The signed-in player's id, or null when signed out (or awaiting email confirmation).
  String? get userId => _db.auth.currentUser?.id;

  /// Name and age given at sign-up.
  Map<String, dynamic> get profile => _db.auth.currentUser?.userMetadata ?? const {};
  String? get email => _db.auth.currentUser?.email;

  /// Returns an error message, or null on success.
  Future<String?> signUp(String email, String password, Map<String, dynamic> profile) => _guard(() async {
        final res = await _db.auth.signUp(email: email, password: password, data: profile);
        // For an email that already has an account, Supabase reports success but sends no email;
        // an empty identities list is the only sign.
        if (res.user?.identities?.isEmpty ?? false) {
          throw const AuthException('This email already has an account. Log in instead.');
        }
        return res;
      });

  Future<String?> signIn(String email, String password) =>
      _guard(() => _db.auth.signInWithPassword(email: email, password: password));

  // shortcut: the link opens the web app; phone builds need a deep link before they can use this.
  Future<String?> sendPasswordReset(String email) =>
      _guard(() => _db.auth.resetPasswordForEmail(email, redirectTo: kIsWeb ? Uri.base.origin : null));

  Future<String?> setPassword(String password) =>
      _guard(() => _db.auth.updateUser(UserAttributes(password: password)));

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
      // Server faults (5xx) carry raw JSON, not a message for players.
      if (e.statusCode?.startsWith('5') ?? false) return 'Something went wrong on our side. Please try again later.';
      return e.message;
    } catch (_) {
      return 'Could not reach the server. Check your connection.';
    }
  }
}
