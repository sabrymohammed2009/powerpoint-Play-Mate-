// MODULE 3 (Hassan): match details, players, leave/cancel
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MatchDetailsScreen extends StatelessWidget {
  final int matchId;
  const MatchDetailsScreen(this.matchId, {super.key});

  Future<void> _open(BuildContext context, Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && context.mounted) {
      toast(context, 'Could not open $uri');
    }
  }

  Future<void> _confirmLeave(BuildContext context, GameMatch m) async {
    final host = appState.isHost(m);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(host ? 'Cancel this match?' : 'Leave this match?'),
        content: Text(host
            ? 'The match is removed for everyone. Refunds are not handled in this demo.'
            : 'Your spot goes back to other players.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep my spot')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.pop(c, true),
            child: Text(host ? 'Cancel match' : 'Leave match'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final msg = appState.leave(m.id);
    Navigator.pop(context);
    toast(context, msg);
  }

  @override
  Widget build(BuildContext context) => Live((context) {
        final m = appState.matchById(matchId);
        if (m == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('This match was cancelled.')));
        }
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        final joined = appState.hasJoined(m);
        final host = appState.isHost(m);
        final played = appState.bookingFor(m.id)?.played ?? false;
        final past = m.start.isBefore(DateTime.now());

        Widget row(IconData icon, String title, String? sub, Widget? action) => ListTile(
              leading: Icon(icon, color: cs.onSurfaceVariant),
              title: Text(title, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: sub == null ? null : Text(sub),
              trailing: action,
            );

        final Widget action;
        if (!joined) {
          action = FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: m.spots <= 0 || past ? null : () => joinMatch(context, m.id),
            child: Text(past
                ? 'Already started'
                : m.spots <= 0
                    ? 'Match full'
                    : 'Join match'),
          );
        } else if (!played) {
          action = OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: cs.error, minimumSize: const Size.fromHeight(52)),
            icon: Icon(host ? Icons.event_busy_outlined : Icons.logout),
            onPressed: () => _confirmLeave(context, m),
            label: Text(host ? 'Cancel match' : 'Leave match'),
          );
        } else {
          action = Text('You played this match.', textAlign: TextAlign.center, style: t.bodyMedium);
        }

        return Scaffold(
          appBar: AppBar(title: Text(m.sport)),
          body: Column(children: [
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(padding: pagePadding, children: [
                    CourtPanel(
                      sport: m.sport,
                      animate: true,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(AppState.whenLabel(m.start),
                            style: const TextStyle(
                                fontSize: 26,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                fontFeatures: AppTheme.tabular)),
                        const SizedBox(height: 6),
                        Text('${m.title} · ${m.venue}', style: const TextStyle(fontSize: 15, height: 1.35)),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    DividedCard([
                      row(
                          Icons.place_outlined,
                          m.venue.split(',').first,
                          m.venue.split(',').last.trim(),
                          IconButton.filledTonal(
                            tooltip: 'Open in Maps',
                            icon: const Icon(Icons.map_outlined),
                            onPressed: () => _open(
                                context, Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': m.venue})),
                          )),
                      row(
                          Icons.person_outline,
                          host ? 'Hosted by you' : 'Hosted by ${m.host}',
                          m.hostEmail,
                          host
                              ? null
                              : IconButton.filledTonal(
                                  tooltip: 'Email the host',
                                  icon: const Icon(Icons.mail_outline),
                                  onPressed: () => _open(
                                      context,
                                      Uri(
                                          scheme: 'mailto',
                                          path: m.hostEmail,
                                          query: 'subject=${Uri.encodeComponent('Play-Mate: ${m.title}')}')),
                                )),
                    ]),
                    SectionHeader('Players', trailing: spotsPill(m)),
                    Card(
                      child: Column(children: [
                        for (final (i, p) in m.players.indexed) ...[
                          if (i > 0) const Divider(indent: 72),
                          ListTile(
                            leading: PlayerAvatar(p),
                            title: Text(appState.playerName(p)),
                            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                              if (i == 0) const StatusPill('Host'),
                              // After a played match, thank teammates with a thumbs up (+5 each).
                              if (played && !appState.isMe(p))
                                IconButton(
                                  tooltip: appState.hasRated(m.id, p) ? 'Thumbs up sent' : 'Give a thumbs up',
                                  color: cs.primary,
                                  icon: Icon(appState.hasRated(m.id, p) ? Icons.thumb_up : Icons.thumb_up_outlined),
                                  onPressed: () => toast(context, appState.rate(m.id, p)),
                                ),
                            ]),
                          ),
                        ],
                        for (var i = 0; i < m.spots; i++) ...[
                          const Divider(indent: 72),
                          ListTile(
                            leading: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.transparent,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: cs.outlineVariant, width: 1.5),
                                ),
                                child: SizedBox.square(
                                    dimension: 40, child: Icon(Icons.add, size: 18, color: cs.onSurfaceVariant)),
                              ),
                            ),
                            title: Text('Open spot', style: TextStyle(color: cs.onSurfaceVariant)),
                          ),
                        ],
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
            Material(
              color: cs.surfaceContainerLowest,
              child: SafeArea(
                top: false,
                child: Container(
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 688), child: action)),
                ),
              ),
            ),
          ]),
        );
      });
}
