// MODULE 4 (Mohamed): points, rewards, quests, guidelines
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Strikes drawn as a referee's cards: first strike yellow, second red.
class StrikeCards extends StatelessWidget {
  final int strikes;
  const StrikeCards(this.strikes, {super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget card(Color color, bool on) => Container(
          width: 20,
          height: 28,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: on ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: on ? color : cs.outlineVariant, width: 1.5),
          ),
        );
    return Semantics(
      label: 'Strikes: $strikes of 2',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        card(const Color(0xFFF2C230), strikes >= 1),
        card(const Color(0xFFD7263D), strikes >= 2),
      ]),
    );
  }
}

Widget guidelinesCard() => Live((context) {
      final t = Theme.of(context).textTheme;
      final cs = Theme.of(context).colorScheme;
      final s = appState.strikes;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Fair play', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'Respect other players. A fair match earns $joinPoints points ($hostPoints if you host), '
                  'and each thumbs up you give a teammate earns $ratingPoints. '
                  'A reported violation is a strike, and two strikes suspend your account.',
                  style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Text(s == 0 ? 'Clean record' : '$s of 2 strikes',
                    style: t.labelLarge?.copyWith(color: s == 0 ? cs.onSurface : cs.error)),
              ]),
            ),
            const SizedBox(width: 12),
            StrikeCards(s),
          ]),
        ),
      );
    });

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});
  @override
  Widget build(BuildContext context) => Live((context) {
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        // Rewards cheapest first; i keeps each reward's saved index for redeem().
        final tiers = rewardTiers.indexed.toList()..sort((a, b) => a.$2.cost.compareTo(b.$2.cost));
        final next = tiers.map((e) => e.$2).where((r) => appState.points < r.cost).toList();
        final (lvl, _) = appState.level;
        final nextLvl = appState.nextLevel;
        final num = TextStyle(fontFeatures: AppTheme.tabular, fontWeight: FontWeight.w700, color: cs.onSurface);
        return ListView(padding: pagePadding, children: [
          const PageHeader('Rewards', subtitle: 'Play fair, earn points, pay less for courts.'),
          CourtPanel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: '${appState.points}',
                    style: const TextStyle(
                        fontSize: 44,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.5,
                        fontFeatures: AppTheme.tabular)),
                TextSpan(
                    text: appState.points == 1 ? ' point' : ' points',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ])),
              const SizedBox(height: 4),
              Text(
                  nextLvl == null
                      ? '$lvl level · top level reached'
                      : '$lvl level · ${nextLvl.$2 - appState.lifetimePoints} more to ${nextLvl.$1}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFeatures: AppTheme.tabular)),
              const SizedBox(height: 12),
              if (next.isNotEmpty) ...[
                LinearProgressIndicator(
                  value: (appState.points / next.first.cost).clamp(0.0, 1.0),
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 8),
                Text('${next.first.cost - appState.points} more for ${next.first.label.toLowerCase()}',
                    style: const TextStyle(fontSize: 14, fontFeatures: AppTheme.tabular)),
              ] else
                const Text('You can redeem any reward.', style: TextStyle(fontSize: 14)),
            ]),
          ),
          if (appState.vouchers.isNotEmpty) ...[
            const SectionHeader('Your vouchers'),
            DividedCard([
              for (final r in appState.vouchers)
                ListTile(
                  leading: Icon(r.perk ? Icons.sports_outlined : Icons.local_offer_outlined, color: cs.primary),
                  title: Text(r.label),
                  subtitle: Text(r.perk ? 'Show this at the venue.' : 'Applied automatically to your next booking.'),
                  trailing: r.perk
                      ? TextButton(onPressed: () => appState.useVoucher(r), child: const Text('Mark used'))
                      : null,
                ),
            ]),
          ],
          const SectionHeader('Redeem'),
          DividedCard([
            for (final (i, r) in tiers)
              ListTile(
                title: Text(r.label, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                subtitle: Text('${r.cost} points', style: const TextStyle(fontFeatures: AppTheme.tabular)),
                trailing: FilledButton.tonal(
                  onPressed: appState.points >= r.cost ? () => toast(context, appState.redeem(i) ?? '') : null,
                  child: const Text('Redeem'),
                ),
              ),
          ]),
          const SectionHeader('Weekly quests'),
          DividedCard([
            for (final q in quests)
              Builder(builder: (context) {
                final p = appState.questProgress(q).clamp(0, q.target);
                final done = p >= q.target;
                final claimed = appState.claimed.contains(q.id);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(q.title, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600))),
                          Text('+${q.points}', style: num.copyWith(color: cs.primary)),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(child: LinearProgressIndicator(value: p / q.target)),
                          const SizedBox(width: 12),
                          Text('$p/${q.target}', style: t.labelMedium?.copyWith(fontFeatures: AppTheme.tabular)),
                        ]),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    claimed
                        ? const StatusPill('Claimed', tone: PillTone.good, icon: Icons.check)
                        : FilledButton(
                            onPressed: done ? () => toast(context, appState.claim(q) ?? '') : null,
                            child: const Text('Claim'),
                          ),
                  ]),
                );
              }),
          ]),
          const SectionHeader('Fair play'),
          guidelinesCard(),
          const SectionHeader('Invite a friend'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Earn 30-45 points when a friend joins with your link.',
                    style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.link, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: appState.inviteLink));
                      toast(context, 'Invite link copied.');
                    },
                    label: const Text('Copy invite link'),
                  ),
                  OutlinedButton(
                    onPressed: () => toast(context, 'Friend joined. +${appState.friendJoined()} points.'),
                    child: const Text('Demo: friend joined'),
                  ),
                ]),
              ]),
            ),
          ),
          const SectionHeader('Points history'),
          if (appState.history.isEmpty)
            const EmptyState(Icons.history, 'No points yet. Complete a fair match to earn your first.')
          else
            DividedCard([
              for (final h in appState.history.take(20))
                ListTile(
                  title: Text(h.label),
                  subtitle: Text(AppState.whenLabel(h.time)),
                  trailing: Text('${h.delta >= 0 ? '+' : ''}${h.delta}',
                      style: num.copyWith(fontSize: 16, color: h.delta >= 0 ? cs.primary : cs.error)),
                ),
            ]),
        ]);
      });
}

class BannedScreen extends StatelessWidget {
  const BannedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Center(child: StrikeCards(2)),
                const SizedBox(height: 24),
                Text('Account suspended', style: t.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(
                  'This account received two strikes for breaking the fair-play rules. '
                  'A production build would also block the device on the server.',
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                OutlinedButton(onPressed: appState.resetDemo, child: const Text('Reset demo')),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
