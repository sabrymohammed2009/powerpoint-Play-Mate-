// MODULE 2 (Adam): sport selection and reservation
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// One row of sport choices; wraps on wide screens, scrolls on phones.
class SportChips extends StatelessWidget {
  const SportChips({super.key});
  @override
  Widget build(BuildContext context) => Live((context) => ChipRow([
        for (final s in sports)
          SportChip(s, selected: appState.sport == s, onTap: () => appState.pickSport(s)),
      ]));
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Live((context) {
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        final open = appState.upcomingMatches.where((m) => !appState.hasJoined(m)).take(3).toList();
        final wide = useHorizontalLayout(context); // the rail already shows the avatar
        return ListView(padding: pagePadding, children: [
          SizedBox(
            height: 56,
            child: Row(children: [
              Expanded(
                child: Text('Play-Mate',
                    style: t.titleLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
              ),
              if (!wide)
                IconButton(
                  tooltip: 'My profile',
                  onPressed: () => appState.setTab(4),
                  icon: const UserAvatar(size: 36),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          CourtPanel(
            markings: appState.sport,
            animate: true,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Book a ${appState.sport.toLowerCase()} court',
                  style: const TextStyle(fontSize: 26, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
              const SizedBox(height: 4),
              const Text('4 venues · next 5 days · from EGP 300',
                  style: TextStyle(fontSize: 14, fontFeatures: AppTheme.tabular)),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.court),
                onPressed: () => appState.setTab(2),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Book a court'),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          const SportChips(),
          const NextGameReminder(),
          SectionHeader('Open matches',
              trailing: TextButton(onPressed: () => appState.setTab(1), child: const Text('See all'))),
          if (open.isEmpty)
            EmptyState(Icons.groups_outlined, 'No open matches right now.',
                actionLabel: 'Host your own', onAction: () => appState.setTab(2))
          else
            for (final m in open) Padding(padding: const EdgeInsets.only(bottom: 8), child: MatchRow(m)),
          const SectionHeader('Your games'),
          const GameList(),
        ]);
      });
}

class BookScreen extends StatelessWidget {
  const BookScreen({super.key});

  static String _hourLabel(int h) {
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12 ${h < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) => Live((context) {
        final cs = Theme.of(context).colorScheme;
        final t = Theme.of(context).textTheme;
        final d = appState.draftDate;
        final v = appState.voucher;
        final h = appState.draftHour;

        Widget cell(String venue, int hour) {
          final taken = appState.isTakenAt(venue, d, hour);
          final past = appState.isPast(d, hour);
          final selected = h == hour && appState.venue == venue;
          final pick = cs.primary;
          final open = !taken && !past;
          final label = '${venue.split(',').first}, ${_hourLabel(hour)}, '
              '${selected ? 'selected' : taken ? 'taken' : past ? 'passed' : 'open'}';
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Semantics(
                button: open,
                selected: selected,
                label: label,
                child: Material(
                  color: selected ? pick : (open ? cs.surfaceContainerLowest : cs.surfaceContainerHighest),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: selected ? pick : (open ? cs.outlineVariant : Colors.transparent)),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: open ? () => appState.pickSlot(venue, hour) : null,
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: selected
                            ? Icon(Icons.check, color: AppTheme.onColor(pick), size: 20)
                            : open
                                ? null // open cells stay blank: an empty court reads as available
                                : Text(taken ? 'Taken' : '–',
                                    style: TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w500, color: cs.onSurfaceVariant)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Column(children: [
          Expanded(
            child: ListView(padding: pagePadding, children: [
              const PageHeader('Book a court', subtitle: 'Choose a sport and day, then tap an open court.'),
              const SportChips(),
              const SectionHeader('Day'),
              SizedBox(
                height: 72,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: appState.days.map((day) {
                    final selected = AppState.dateKey(day) == AppState.dateKey(d);
                    final parts = AppState.dateLabel(day).split(' '); // [Mon, 12, Dec]
                    final fg = selected ? cs.onPrimary : cs.onSurface;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Material(
                        color: selected ? cs.primary : cs.surfaceContainerLowest,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: selected ? cs.primary : cs.outlineVariant),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => appState.pickDate(day),
                          child: SizedBox(
                            width: 60,
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(parts[0], style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.8))),
                              Text(parts[1],
                                  style: TextStyle(
                                      fontSize: 20, fontWeight: FontWeight.w700, color: fg, fontFeatures: AppTheme.tabular)),
                            ]),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              SectionHeader('Courts', trailing: Text(AppState.dateLabel(d), style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 9, 12),
                  child: Column(children: [
                    Row(children: [
                      const SizedBox(width: 120),
                      for (final hour in slotHours)
                        Expanded(
                          child: Text(_hourLabel(hour),
                              textAlign: TextAlign.center,
                              style: t.labelMedium?.copyWith(
                                  color: cs.onSurfaceVariant, fontFeatures: AppTheme.tabular)),
                        ),
                    ]),
                    const SizedBox(height: 4),
                    for (final venue in venues)
                      Row(children: [
                        SizedBox(
                          width: 120,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(venue.split(',').first,
                                maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(venue.split(',').last.trim(),
                                maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                          ]),
                        ),
                        for (final hour in slotHours) cell(venue, hour),
                      ]),
                  ]),
                ),
              ),
            ]),
          ),
          // Summary and the one primary action, in thumb reach.
          Material(
            // Same as the page ground, so on wide screens no white slab overhangs the column.
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SafeArea(
              top: false,
              child: Container(
                // Rule and padding line up with the page's 16px content edges.
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(children: [
                  Expanded(
                    child: h == null
                        ? Text('Tap an open court to continue', style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant))
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                            Text(appState.venue.split(',').first,
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text('${AppState.dateLabel(d)} · ${_hourLabel(h)}',
                                style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant, fontFeatures: AppTheme.tabular)),
                            Row(children: [
                              Text('EGP ${appState.price}',
                                  style: t.titleLarge?.copyWith(fontFeatures: AppTheme.tabular)),
                              if (v != null) ...[
                                const SizedBox(width: 8),
                                Text('EGP $basePrice',
                                    style: t.bodySmall?.copyWith(
                                        decoration: TextDecoration.lineThrough, color: cs.onSurfaceVariant)),
                              ],
                            ]),
                          ]),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: h == null
                        ? null
                        : () {
                            final err = appState.reserve();
                            if (err != null) return toast(context, err);
                            showBookingConfirmation(context, appState.bookings.first);
                          },
                    child: const Text('Reserve'),
                  ),
                ]),
              ),
            ),
          ),
        ]);
      });
}
