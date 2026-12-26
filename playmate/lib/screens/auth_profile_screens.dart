// MODULE 1 (Sabry): sign-up, login, profile
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'rewards_screen.dart' show guidelinesCard;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _name = TextEditingController(), _age = TextEditingController();
  final _email = TextEditingController(), _pw = TextEditingController();
  bool _login = appState.cloud.linkFailed;
  bool _showPw = false;
  String? _error = appState.cloud.linkFailed ? 'That email link has expired or was already used.' : null;
  String? _notice; // a non-error message, like "check your email"
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    final msg = _login
        ? await appState.login(_email.text, _pw.text)
        : await appState.signUp(_name.text, _age.text, _email.text, _pw.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      final confirm = msg == AppState.confirmEmailNotice;
      if (confirm) _login = true; // next step is logging in
      _notice = confirm ? msg : null;
      _error = confirm ? null : msg;
    });
  }

  Future<void> _forgot() async {
    setState(() => _busy = true);
    final err = await appState.sendPasswordReset(_email.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = err == null ? AppState.resetNotice : null;
      _error = err;
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _age, _email, _pw]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                CourtPanel(
                  animate: true,
                  lineOpacity: 0.14, // headline spans the centre circle here
                  padding: const EdgeInsets.fromLTRB(20, 12, 8, 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Expanded(
                        child: Text('Play-Mate',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                      ),
                      ThemeToggleButton(color: Colors.white),
                    ]),
                    const SizedBox(height: 32),
                    Text(_login ? 'Welcome back' : 'Find your people.\nPlay the sports you love.',
                        style: const TextStyle(fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
                  ]),
                ),
                const SizedBox(height: 24),
                Text(_login ? 'Log in to see your games and points.' : 'Create a free account to book courts and join matches.',
                    style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 16),
                if (!_login) ...[
                  TextField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline))),
                  const SizedBox(height: 12),
                  TextField(
                      controller: _age,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Age', prefixIcon: Icon(Icons.cake_outlined))),
                  const SizedBox(height: 12),
                ],
                TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline))),
                const SizedBox(height: 12),
                TextField(
                  controller: _pw,
                  obscureText: !_showPw,
                  onSubmitted: (_) => _submit(),
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Password (6+ characters)',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _showPw ? 'Hide password' : 'Show password',
                      icon: Icon(_showPw ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _showPw = !_showPw),
                    ),
                  ),
                ),
                if (_login)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: _busy ? null : _forgot, child: const Text('Forgot password?')),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.error_outline, color: cs.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: TextStyle(color: cs.error))),
                    ]),
                  ),
                if (_notice != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.mark_email_unread_outlined, color: cs.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_notice!)),
                    ]),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text(_login ? 'Log in' : 'Create account'),
                ),
                const SizedBox(height: 8),
                TextButton(
                    onPressed: () => setState(() {
                          _login = !_login;
                          _error = null;
                          _notice = null;
                        }),
                    child: Text(_login ? 'New here? Create an account' : 'Already a member? Log in')),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown after opening a password reset link.
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});
  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _pw = TextEditingController();
  String? _error;
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    final err = await appState.setNewPassword(_pw.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Choose a new password', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pw,
                    obscureText: true,
                    onSubmitted: (_) => _submit(),
                    autofillHints: const [AutofillHints.newPassword],
                    decoration: InputDecoration(
                        labelText: 'New password (6+ characters)',
                        prefixIcon: const Icon(Icons.lock_outline),
                        errorText: _error,
                        errorMaxLines: 3),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: _busy ? null : _submit,
                    child: const Text('Save password'),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Live((context) {
        final a = appState.account!;
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        return ListView(padding: pagePadding, children: [
          const PageHeader('Profile'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: [
                  const UserAvatar(size: 72, editable: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.name, style: t.titleLarge),
                      const SizedBox(height: 2),
                      Text(a.email, style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                      Text('Age ${a.age}', style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Edit profile',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => showDialog<void>(context: context, builder: (_) => const _EditProfileDialog()),
                  ),
                ]),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Row(children: [
                  _ProfileStat('${appState.played}', 'Played'),
                  _ProfileStat('${appState.points}', 'Points'),
                  _ProfileStat(appState.level.$1, 'Level'),
                  _ProfileStat('${appState.strikes}/2', 'Strikes'),
                ]),
              ]),
            ),
          ),
          const SectionHeader('My bookings'),
          const GameList(),
          const SectionHeader('Display'),
          const DisplaySettingsCard(),
          const SectionHeader('Fair play'),
          guidelinesCard(),
          const SizedBox(height: 32),
          // Log out stands alone at the end, away from everyday controls.
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: cs.error),
            onPressed: appState.logout,
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ]);
      });
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog();
  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final _name = TextEditingController(text: appState.account!.name);
  late final _age = TextEditingController(text: '${appState.account!.age}');
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  void _save() {
    final err = appState.updateProfile(_name.text, _age.text);
    if (err != null) return setState(() => _error = err);
    Navigator.pop(context);
    toast(context, 'Profile updated.');
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 12),
          TextField(
              controller: _age,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(labelText: 'Age', prefixIcon: Icon(Icons.cake_outlined))),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      );
}

class _ProfileStat extends StatelessWidget {
  final String value, label;
  const _ProfileStat(this.value, this.label);
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Column(children: [
        Text(value, style: t.titleLarge?.copyWith(fontFeatures: AppTheme.tabular)),
        Text(label, style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]),
    );
  }
}
