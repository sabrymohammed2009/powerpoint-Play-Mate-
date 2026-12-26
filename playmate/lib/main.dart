import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'cloud.dart';
import 'screens/auth_profile_screens.dart';
import 'screens/explore_screen.dart';
import 'screens/home_book_screens.dart';
import 'screens/rewards_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  appState.cloud = await Cloud.connect(); // Supabase: accounts and saved player data
  await appState.loadSettings(); // restore theme, layout and a signed-in player before first frame
  runApp(const PlayMateApp());
}

class PlayMateApp extends StatelessWidget {
  const PlayMateApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => MaterialApp(
        title: 'Play-Mate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: appState.themeMode,
        // Let mouse and trackpad drag sideways-scrolling rows on web/desktop.
        scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        }),
        home: Builder(builder: (context) {
          if (appState.cloud.recovering) return const NewPasswordScreen();
          if (!appState.loggedIn) return const AuthScreen();
          if (appState.banned) return const BannedScreen();
          return const AppShell();
        }),
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _items = [
    (Icons.home_outlined, Icons.home, 'Home'),
    (Icons.groups_outlined, Icons.groups, 'Matches'),
    (Icons.event_available_outlined, Icons.event_available, 'Book'),
    (Icons.emoji_events_outlined, Icons.emoji_events, 'Rewards'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          const pages = [HomeScreen(), ExploreScreen(), BookScreen(), RewardsScreen(), ProfileScreen()];
          // Soft fade between tabs.
          final page = AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(key: ValueKey(appState.tab), child: pages[appState.tab]),
          );

          if (useHorizontalLayout(context)) {
            return Scaffold(
              body: SafeArea(
                child: Row(children: [
                  NavigationRail(
                    selectedIndex: appState.tab,
                    onDestinationSelected: appState.setTab,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: GestureDetector(onTap: () => appState.setTab(4), child: const UserAvatar(size: 44)),
                    ),
                    trailing: const Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(padding: EdgeInsets.only(bottom: 12), child: ThemeToggleButton()),
                      ),
                    ),
                    destinations: [
                      for (final (icon, selected, label) in _items)
                        NavigationRailDestination(
                            icon: Icon(icon), selectedIcon: Icon(selected), label: Text(label)),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  // Keep content readable on wide screens.
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: page),
                    ),
                  ),
                ]),
              ),
            );
          }

          return Scaffold(
            body: SafeArea(child: page),
            bottomNavigationBar: NavigationBar(
              selectedIndex: appState.tab,
              onDestinationSelected: appState.setTab,
              destinations: [
                for (final (icon, selected, label) in _items)
                  NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: label),
              ],
            ),
          );
        },
      );
}
