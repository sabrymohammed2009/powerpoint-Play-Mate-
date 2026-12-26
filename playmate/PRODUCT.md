# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

One Flutter codebase used equally on phones (Android/iOS) and in a desktop or mobile browser. Layout adapts: bottom navigation in portrait, side rail in landscape/wide windows.

## Users

Young players (roughly 16-30), mostly students and young adults in Egypt, who open the app on the go to find a casual game, fill a spot, or book a court for their group.

## Product Purpose

Play-Mate gets people playing: book a court slot at a venue, or join an open match that needs players. Success is a full match that actually gets played, fairly.

## Positioning

Booking and finding players happen in one place, and fair play is built in: completing a match fairly earns points that turn into real discounts, while reported violations add strikes (two strikes suspend the account).

## Operating Context

Used quickly, often outdoors or in transit, between classes or before heading to a venue. Prices are in EGP. Venues are named places in Cairo and Giza areas.

## Capabilities and Constraints

- Sports: Football, Basketball, Tennis, Volleyball, Padel, Badminton.
- Book: pick sport, venue, date (next 5 days) and hour slot; base price EGP 300; vouchers discount it.
- Explore: search and filter open matches by sport and day; join; see match details (players, open spots, host, map link, email host); leave or cancel.
- Rewards: points from fair matches, quests, referrals; redeem 500/1000/2000 points for 25%/50%/free; points history.
- Safety: complete (fair) or report violation; strikes; suspension screen.
- Profile: picture, edit name/age, bookings, display settings (theme System/Light/Dark, layout Auto/Vertical/Horizontal), log out.
- Booking confirmation popup plus email (EmailJS; mailto fallback until configured).
- Data is saved on the device; one account per device. Firebase is an open decision.
- All current features must keep working unchanged.

## Brand Commitments

- Name: Play-Mate.
- Brand colour: teal (#13919F) stays.
- The Phase 2 project-documents screens are no longer linked from the app (owner's request, 2026-12-11); the code in lib/screens/project_screens.dart is kept but unreachable.

## Evidence on Hand

Sample matches, hosts and venues in `lib/app_state.dart` are demonstration data, not real venues or people. No testimonials, user counts, or partner venues exist; do not invent any.

## Product Principles

1. Get to a game in as few taps as possible.
2. Fair play is the product, not a footnote: make points, strikes and rules visible and honest.
3. Clear over clever: a first-time player understands every screen at a glance.
4. Works the same on a phone in the sun and on a laptop.

## Accessibility & Inclusion

Readable contrast in light and dark (text opposite to its background), tap targets at least 48px, works in portrait and landscape.
