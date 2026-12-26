# Play-Mate (Flutter)

Book a sports court or join an open match, and earn points for fair play.

## Features
- **Accounts:** sign up, log in, edit your profile and picture.
- **Booking:** pick a sport, day, court and time; taken and past slots are blocked.
- **Matches:** search and filter open matches, see the players, join or leave.
- **Rewards:** points, levels, quests, and vouchers that lower the booking price.
- **Fair play:** rate teammates and report violations; two strikes suspend the account.
- **Display:** light or dark theme, vertical or horizontal layout.

## Run it
From this folder, with a Flutter version that includes Dart 3:
1. `flutter pub get`
2. `flutter run -d chrome` (or `-d windows`)

Tests: `flutter test`

## Tools
Flutter and Dart, Supabase (accounts and saved player data), shared_preferences,
image_picker, url_launcher, flutter_test.

## Who owns which code
| Member | Files |
|---|---|
| Sabry Farag | lib/screens/auth_profile_screens.dart + MODULE 1 in lib/app_state.dart |
| Adam Hossam Sharaf | lib/screens/home_book_screens.dart + MODULE 2 in lib/app_state.dart |
| Hassan Radwan | lib/screens/explore_screen.dart, lib/screens/match_details_screen.dart + MODULE 3 in lib/app_state.dart |
| Mohamed Ali | lib/screens/rewards_screen.dart + MODULE 4 in lib/app_state.dart |

Shared: lib/main.dart, lib/cloud.dart, lib/email_service.dart, lib/theme.dart, lib/widgets/common.dart.

## Current limits
- Open matches are sample data, and matches are not shared between users yet.
- Player data is saved online in Supabase; the profile picture and display settings stay on the device.
- Payments, real venues and device bans are out of scope.
- The Phase 2 project documents are not part of the app; their old screens are in `../phase2_docs_backup`.
