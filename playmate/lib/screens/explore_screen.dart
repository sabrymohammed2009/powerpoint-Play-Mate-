// MODULE 3 (Hassan): find players and join a match
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/common.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

const _dayFilters = ['Any day', 'Today', 'Tomorrow', 'This week'];

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  String _q = '';
  String? _sport; // null = all sports
  int _day = 0; // index into _dayFilters

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _dayMatches(DateTime start) {
    final n = DateTime.now();
    final days = DateTime(start.year, start.month, start.day).difference(DateTime(n.year, n.month, n.day)).inDays;
    return switch (_day) { 1 => days == 0, 2 => days == 1, 3 => days < 7, _ => true };
  }

  void _clear() => setState(() {
        _q = '';
        _search.clear();
        _sport = null;
        _day = 0;
      });

  @override
  Widget build(BuildContext context) => Live((context) {
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        final q = _q.toLowerCase();
        final list = appState.upcomingMatches
            .where((m) => _sport == null || m.sport == _sport)
            .where((m) => _dayMatches(m.start))
            .where((m) => '${m.sport} ${m.title} ${m.venue}'.toLowerCase().contains(q))
            .toList();
        final filtered = _q.isNotEmpty || _sport != null || _day != 0;
        return ListView(padding: pagePadding, children: [
          const PageHeader('Find a match', subtitle: 'Open games that need players.'),
          TextField(
            controller: _search,
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: 'Search sport, match or venue',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _q.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() {
                        _q = '';
                        _search.clear();
                      }),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          ChipRow([
            for (final s in [null, ...sports])
              SportChip(s, selected: _sport == s, onTap: () => setState(() => _sport = s)),
          ]),
          const SizedBox(height: 8),
          ChipRow([
            for (var i = 0; i < _dayFilters.length; i++)
              ChoiceChip(
                showCheckmark: false,
                label: Text(_dayFilters[i]),
                selected: _day == i,
                onSelected: (_) => setState(() => _day = i),
              ),
          ]),
          SectionHeader(
            '${list.length} ${list.length == 1 ? 'match' : 'matches'}',
            trailing: filtered ? TextButton(onPressed: _clear, child: const Text('Clear filters')) : null,
          ),
          if (list.isEmpty)
            EmptyState(Icons.search_off, 'No matches fit these filters.',
                actionLabel: filtered ? 'Clear filters' : 'Book a court',
                onAction: filtered ? _clear : () => appState.setTab(2))
          else
            for (final m in list) Padding(padding: const EdgeInsets.only(bottom: 8), child: MatchRow(m)),
          if (list.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Tap a match to see players and the venue.',
                  textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            ),
        ]);
      });
}
