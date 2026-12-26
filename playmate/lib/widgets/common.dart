import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_state.dart';
import '../email_service.dart';
import '../screens/match_details_screen.dart';
import '../theme.dart';

/// Rebuilds its child whenever appState changes.
class Live extends StatelessWidget {
  final Widget Function(BuildContext) builder;
  const Live(this.builder, {super.key});
  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: appState, builder: (c, _) => builder(c));
}

/// True when the horizontal (side rail) layout should be used.
bool useHorizontalLayout(BuildContext context) => switch (appState.layoutMode) {
      LayoutMode.horizontal => true,
      LayoutMode.vertical => false,
      LayoutMode.auto => MediaQuery.sizeOf(context).aspectRatio > 1, // wider than tall
    };

/// A card listing [children] with a thin divider between each.
class DividedCard extends StatelessWidget {
  final List<Widget> children;
  const DividedCard(this.children, {super.key});
  @override
  Widget build(BuildContext context) => Card(
        child: Column(children: [
          for (final (i, w) in children.indexed) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            w,
          ],
        ]),
      );
}

/// A row of chips: wraps on wide screens, scrolls sideways on phones.
class ChipRow extends StatelessWidget {
  final List<Widget> children;
  const ChipRow(this.children, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => c.maxWidth >= 600
            ? Wrap(spacing: 8, runSpacing: 8, children: children)
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final w in children) Padding(padding: const EdgeInsets.only(right: 8), child: w),
                ]),
              ),
      );
}

/// A sport choice chip; selected takes that sport's court colour.
class SportChip extends StatelessWidget {
  final String? sport; // null = "All sports"
  final bool selected;
  final VoidCallback onTap;
  const SportChip(this.sport, {required this.selected, required this.onTap, super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = sport == null ? cs.primary : sportColor(sport!);
    final fg = AppTheme.onColor(bg);
    return ChoiceChip(
      avatar: sport == null ? null : Icon(sportIcon(sport!), size: 18, color: selected ? fg : bg),
      showCheckmark: false,
      selectedColor: bg,
      side: BorderSide(color: selected ? bg : cs.outlineVariant),
      label: Text(sport ?? 'All sports', style: TextStyle(color: selected ? fg : cs.onSurface)),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

/// Standard padding for every tab's scrolling page (8-point grid).
const pagePadding = EdgeInsets.fromLTRB(16, 8, 16, 32);

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

void openMatch(BuildContext context, int matchId) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailsScreen(matchId)));

/// Joins a match, then shows the confirmation.
void joinMatch(BuildContext context, int matchId) {
  final err = appState.join(matchId);
  if (err != null) return toast(context, err);
  showBookingConfirmation(context, appState.bookings.first);
}

// ---------------------------------------------------------------- headings

/// Page title with optional subtitle and trailing action.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const PageHeader(this.title, {this.subtitle, this.trailing, super.key});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.headlineMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            ],
          ]),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

/// Heading above a group: more space above than below.
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionHeader(this.title, {this.trailing, super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 8),
        child: SizedBox(
          height: 40,
          child: Row(children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            if (trailing != null) trailing!,
          ]),
        ),
      );
}

// ---------------------------------------------------------------- court world

/// A flat court surface with that sport's white markings. Text inside is white or black,
/// whichever contrasts with the surface. [animate] draws the lines in once.
class CourtPanel extends StatelessWidget {
  final String? sport; // surface colour; null = the home (teal) court
  final String? markings; // which court's lines to draw; defaults to [sport]
  final Widget child;
  final bool animate;
  final EdgeInsets padding;
  final double radius;
  final double lineOpacity; // lower it when text sits over the centre of the court
  const CourtPanel({
    required this.child,
    this.sport,
    this.markings,
    this.lineOpacity = 0.32,
    this.animate = false,
    this.padding = const EdgeInsets.all(20),
    this.radius = 16,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bg = sport == null ? AppTheme.court : sportColor(sport!);
    final fg = AppTheme.onColor(bg);
    final still = !animate || MediaQuery.of(context).disableAnimations;
    final lineSport = markings ?? sport ?? 'Football';
    Widget lines(double p) => CustomPaint(painter: CourtLinesPainter(lineSport, progress: p, opacity: lineOpacity));
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: bg,
        child: Stack(children: [
          Positioned.fill(
            // Own layer: the draw-in animation repaints only the lines, not the text above.
            child: RepaintBoundary(
              child: still
                  ? lines(1)
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutExpo,
                      builder: (_, p, __) => lines(p),
                    ),
            ),
          ),
          Padding(
            padding: padding,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: fg),
              child: IconTheme.merge(data: IconThemeData(color: fg), child: child),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Square tile in a sport's court colour with its icon.
class SportAvatar extends StatelessWidget {
  final String sport;
  final double size;
  const SportAvatar(this.sport, {this.size = 40, super.key});
  @override
  Widget build(BuildContext context) {
    final bg = sportColor(sport);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.24)),
      child: Icon(sportIcon(sport), color: AppTheme.onColor(bg), size: size * 0.55),
    );
  }
}

enum PillTone { neutral, good, warn, bad }

/// Compact status label.
class StatusPill extends StatelessWidget {
  final String label;
  final PillTone tone;
  final IconData? icon;
  const StatusPill(this.label, {this.tone = PillTone.neutral, this.icon, super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Color fg = switch (tone) {
      PillTone.good => dark ? const Color(0xFF6FD3A0) : const Color(0xFF1F6B44),
      PillTone.warn => dark ? const Color(0xFFF2C26B) : const Color(0xFF8A5A00),
      PillTone.bad => cs.error,
      PillTone.neutral => cs.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: fg.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
        Flexible(
          child: Text(label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700, fontFeatures: AppTheme.tabular)),
        ),
      ]),
    );
  }
}

/// Spots left as a pill, coloured by urgency.
StatusPill spotsPill(GameMatch m) => StatusPill(
      m.spots <= 0 ? 'Full' : '${m.spots} ${m.spots == 1 ? 'spot' : 'spots'} left',
      tone: m.spots <= 0 ? PillTone.bad : (m.spots == 1 ? PillTone.warn : PillTone.good),
      icon: Icons.group_outlined,
    );

/// Placeholder for an empty list, with an optional next step.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState(this.icon, this.message, {this.actionLabel, this.onAction, super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(children: [
          Icon(icon, size: 32, color: cs.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
          if (actionLabel != null) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ] else
            const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- people

/// The user's profile picture, or their initials when none is set.
class UserAvatar extends StatelessWidget {
  final double size;
  final bool editable;
  const UserAvatar({this.size = 40, this.editable = false, super.key});

  @override
  Widget build(BuildContext context) => Live((context) {
        final img = appState.avatar;
        final circle = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.court,
            image: img == null ? null : DecorationImage(image: MemoryImage(img), fit: BoxFit.cover),
          ),
          alignment: Alignment.center,
          child: img == null
              ? Text(appState.initials,
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.36))
              : null,
        );
        if (!editable) return circle;
        return Stack(clipBehavior: Clip.none, children: [
          Material(
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            color: Colors.transparent,
            child: InkWell(onTap: () => showAvatarOptions(context), child: circle),
          ),
          Positioned(
            right: -10,
            bottom: -10,
            child: IconButton.filled(
              tooltip: 'Change profile picture',
              iconSize: 16,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.photo_camera_outlined),
              onPressed: () => showAvatarOptions(context),
            ),
          ),
        ]);
      });
}

/// Bottom sheet to pick, take or remove the profile picture.
Future<void> showAvatarOptions(BuildContext context) async {
  Future<void> pick(ImageSource source) async {
    Navigator.pop(context);
    try {
      // Small, compressed image keeps on-device storage tiny.
      final file = await ImagePicker()
          .pickImage(source: source, maxWidth: 512, maxHeight: 512, imageQuality: 80);
      if (file == null) return; // user cancelled
      await appState.setAvatar(await file.readAsBytes());
      if (context.mounted) toast(context, 'Profile picture updated.');
    } catch (e) {
      if (context.mounted) toast(context, 'Could not load that image.');
    }
  }

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => pick(ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take a photo'),
            onTap: () => pick(ImageSource.camera),
          ),
          if (appState.avatar != null)
            ListTile(
              leading: Icon(Icons.delete_outline, color: Theme.of(sheet).colorScheme.error),
              title: Text('Remove picture', style: TextStyle(color: Theme.of(sheet).colorScheme.error)),
              onTap: () {
                Navigator.pop(sheet);
                appState.setAvatar(null);
              },
            ),
        ]),
      ),
    ),
  );
}

/// Small circle with a player's initials (or your own picture).
class PlayerAvatar extends StatelessWidget {
  final String player;
  final double size;
  const PlayerAvatar(this.player, {this.size = 40, super.key});
  @override
  Widget build(BuildContext context) {
    if (appState.isMe(player)) return UserAvatar(size: size);
    final cs = Theme.of(context).colorScheme;
    final letters = player.split(RegExp(r'[\s.]+')).where((p) => p.isNotEmpty).take(2).map((p) => p[0]).join();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: cs.surfaceContainerHighest,
      child: Text(letters.toUpperCase(),
          style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700, fontSize: size * 0.34)),
    );
  }
}

// ---------------------------------------------------------------- matches & games

/// Day on top, time below, both in tabular figures: the fixture-list time block.
class TimeBlock extends StatelessWidget {
  final DateTime start;
  final Color? color;
  const TimeBlock(this.start, {this.color, super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final whole = AppState.whenLabel(start).split(',').first; // Today / Tomorrow / Mon 14 Dec
    final day = whole.split(' ').take(2).join(' '); // keep "Mon 14", drop the month
    final time = AppState.timeLabel(start).split(' ');
    return SizedBox(
      width: 64,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(day,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color ?? cs.onSurfaceVariant)),
        Text(time[0],
            style: TextStyle(
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w700,
                fontFeatures: AppTheme.tabular,
                color: color ?? cs.onSurface)),
        Text(time[1], style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color ?? cs.onSurfaceVariant)),
      ]),
    );
  }
}

/// One open match as a fixture row: time, sport, venue, spots, Join.
class MatchRow extends StatelessWidget {
  final GameMatch match;
  const MatchRow(this.match, {super.key});
  @override
  Widget build(BuildContext context) {
    final m = match;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final joined = appState.hasJoined(m);
    final full = m.spots <= 0;
    return Card(
      child: InkWell(
        onTap: () => openMatch(context, m.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(children: [
            TimeBlock(m.start),
            const SizedBox(width: 12),
            SportAvatar(m.sport),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(m.venue.split(',').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 8),
                spotsPill(m),
              ]),
            ),
            const SizedBox(width: 8),
            if (joined)
              StatusPill(appState.isHost(m) ? 'Hosting' : 'Joined', tone: PillTone.good, icon: Icons.check)
            else
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(72, 40), padding: const EdgeInsets.symmetric(horizontal: 16)),
                onPressed: full ? null : () => joinMatch(context, m.id),
                child: Text(full ? 'Full' : 'Join'),
              ),
          ]),
        ),
      ),
    );
  }
}

/// The user's games: open details on tap; complete or report once played.
class GameList extends StatelessWidget {
  const GameList({super.key});
  @override
  Widget build(BuildContext context) => Live((context) {
        if (appState.bookings.isEmpty) {
          return EmptyState(Icons.event_available_outlined, 'No games yet. Book a court or join an open match.',
              actionLabel: 'Book a court', onAction: () => appState.setTab(2));
        }
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        return Column(
          children: [
            for (final b in appState.bookings)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: InkWell(
                    onTap: () => openMatch(context, b.matchId),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          TimeBlock(b.start),
                          const SizedBox(width: 12),
                          SportAvatar(b.sport),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(b.sport, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(
                                '${b.type == 'host' ? 'You booked' : 'You joined'}'
                                '${b.price != null ? ' · EGP ${b.price}' : ''}\n${b.venue}',
                                style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ]),
                          ),
                          StatusPill(
                            b.played ? 'Played' : 'Upcoming',
                            tone: b.played ? PillTone.good : PillTone.neutral,
                          ),
                        ]),
                        if (!b.played) ...[
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 8),
                          // Report sits apart from Complete so it is never hit by accident.
                          Row(children: [
                            FilledButton.icon(
                              icon: const Icon(Icons.check, size: 18),
                              onPressed: () => toast(context, appState.finish(b.id, true)),
                              label: const Text('Complete'),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: cs.error),
                              icon: const Icon(Icons.flag_outlined, size: 18),
                              onPressed: () => toast(context, appState.finish(b.id, false)),
                              label: const Text('Report'),
                            ),
                          ]),
                        ],
                      ]),
                    ),
                  ),
                ),
              ),
          ],
        );
      });
}

/// Your next game within 24 hours.
class NextGameReminder extends StatelessWidget {
  const NextGameReminder({super.key});
  @override
  Widget build(BuildContext context) => Live((context) {
        final b = appState.nextGame;
        if (b == null) return const SizedBox.shrink();
        final left = b.start.difference(DateTime.now());
        if (left.inHours >= 24) return const SizedBox.shrink();
        final cs = Theme.of(context).colorScheme;
        final t = Theme.of(context).textTheme;
        final soon = left.inMinutes <= 60;
        final inText = left.inHours > 0 ? '${left.inHours} h ${left.inMinutes % 60} min' : '${left.inMinutes} min';
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Card(
            child: InkWell(
              onTap: () => openMatch(context, b.matchId),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  SportAvatar(b.sport, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Next game in $inText',
                          style: t.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700, color: soon ? cs.error : cs.onSurface)),
                      const SizedBox(height: 2),
                      Text('${b.sport} · ${AppState.timeLabel(b.start)} · ${b.venue}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                    ]),
                  ),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ]),
              ),
            ),
          ),
        );
      });
}

// ---------------------------------------------------------------- confirmation

/// Confirmation sheet with the booking details, plus a button to email them to yourself.
Future<void> showBookingConfirmation(BuildContext context, Booking b) {
  final a = appState.account!;
  final mailto = Uri(
      scheme: 'mailto',
      path: a.email,
      query: 'subject=${Uri.encodeComponent(confirmationSubject(b))}'
          '&body=${Uri.encodeComponent(confirmationBody(b, a))}');

  Widget line(BuildContext c, IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 20, color: Theme.of(c).colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ]),
      );

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) {
      final t = Theme.of(c).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CourtPanel(
              sport: b.sport,
              animate: true,
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.type == 'host' ? 'Booking confirmed' : 'You joined the match',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
                    const SizedBox(height: 4),
                    Text('${AppState.dateLabel(b.start)} · ${AppState.timeLabel(b.start)}',
                        style: const TextStyle(fontSize: 16, fontFeatures: AppTheme.tabular)),
                  ]),
                ),
                Icon(sportIcon(b.sport), size: 32),
              ]),
            ),
            const SizedBox(height: 16),
            line(c, sportIcon(b.sport), b.sport),
            line(c, Icons.place_outlined, b.venue),
            if (b.price != null) line(c, Icons.payments_outlined, 'EGP ${b.price}'),
            line(c, Icons.confirmation_number_outlined, 'Booking #${b.id}'),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.outgoing_mail),
                label: const Text('Send it from my email app'),
                onPressed: () => launchUrl(mailto),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.pop(c), child: Text('Done', style: t.labelLarge?.copyWith(color: Theme.of(c).colorScheme.onPrimary))),
          ]),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------- settings

/// One-tap switch between light and dark mode.
class ThemeToggleButton extends StatelessWidget {
  final Color? color;
  const ThemeToggleButton({this.color, super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      color: color,
      tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () => appState.setThemeMode(dark ? ThemeMode.light : ThemeMode.dark),
    );
  }
}

/// Theme (system/light/dark) and layout (auto/vertical/horizontal) settings.
class DisplaySettingsCard extends StatelessWidget {
  const DisplaySettingsCard({super.key});
  @override
  Widget build(BuildContext context) => Live((context) {
        final t = Theme.of(context).textTheme;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Theme', style: t.labelLarge),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('System')),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  selected: {appState.themeMode},
                  onSelectionChanged: (s) => appState.setThemeMode(s.first),
                ),
              ),
              const SizedBox(height: 16),
              Text('Layout', style: t.labelLarge),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<LayoutMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: LayoutMode.auto, label: Text('Auto')),
                    ButtonSegment(value: LayoutMode.vertical, label: Text('Vertical')),
                    ButtonSegment(value: LayoutMode.horizontal, label: Text('Horizontal')),
                  ],
                  selected: {appState.layoutMode},
                  onSelectionChanged: (s) => appState.setLayoutMode(s.first),
                ),
              ),
            ]),
          ),
        );
      });
}
