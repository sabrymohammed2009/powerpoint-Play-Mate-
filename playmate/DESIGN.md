---
name: Play-Mate
description: Book a court, join an open match, keep your own games in view.
colors:
  court-teal: "#0F7A84"
  brand-teal: "#13919F"
  court-teal-night: "#4FC3CC"
  ground: "#F2F5F5"
  ground-night: "#0B1315"
  card: "#FFFFFF"
  card-night: "#142023"
  well: "#E9EEEF"
  well-high: "#E3E9EA"
  well-highest: "#DCE4E5"
  line: "#D5DEDF"
  line-night: "#2A3C40"
  ink: "#000000"
  ink-night: "#FFFFFF"
  turf-green: "#2E7A4E"
  hardwood-orange: "#B9622A"
  clay-red: "#AE4F38"
  sand-gold: "#C99A3F"
  padel-blue: "#2B5FAF"
  badminton-violet: "#684DAB"
  status-good: "#1F6B44"
  status-warn: "#8A5A00"
  referee-yellow: "#F2C230"
  referee-red: "#D7263D"
typography:
  panel-headline:
    fontFamily: "Roboto, sans-serif"
    fontSize: "26px"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.6px"
    fontFeature: "tnum"
  headline:
    fontFamily: "Roboto, sans-serif"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.29
    letterSpacing: "-0.6px"
  title:
    fontFamily: "Roboto, sans-serif"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1.27
    letterSpacing: "-0.2px"
  section:
    fontFamily: "Roboto, sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.5
  row-title:
    fontFamily: "Roboto, sans-serif"
    fontSize: "14px"
    fontWeight: 700
    lineHeight: 1.43
  body:
    fontFamily: "Roboto, sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.43
  body-small:
    fontFamily: "Roboto, sans-serif"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.33
  label:
    fontFamily: "Roboto, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.43
  figure:
    fontFamily: "Roboto, sans-serif"
    fontSize: "20px"
    fontWeight: 700
    lineHeight: 1.2
    fontFeature: "tnum"
  pill:
    fontFamily: "Roboto, sans-serif"
    fontSize: "12px"
    fontWeight: 700
    fontFeature: "tnum"
rounded:
  pill: "6px"
  chip: "8px"
  control: "10px"
  card: "12px"
  panel: "16px"
  sheet: "20px"
spacing:
  xxs: "4px"
  xs: "8px"
  sm: "12px"
  md: "16px"
  lg: "20px"
  xl: "24px"
  xxl: "32px"
components:
  button-primary:
    backgroundColor: "{colors.court-teal}"
    textColor: "{colors.card}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    padding: "0 20px"
    height: "48px"
  button-primary-tall:
    backgroundColor: "{colors.court-teal}"
    textColor: "{colors.card}"
    rounded: "{rounded.control}"
    height: "52px"
  button-on-court:
    backgroundColor: "{colors.card}"
    textColor: "{colors.court-teal}"
    rounded: "{rounded.control}"
    height: "48px"
  button-outlined:
    backgroundColor: "{colors.card}"
    textColor: "{colors.court-teal}"
    rounded: "{rounded.control}"
    padding: "0 20px"
    height: "48px"
  button-row-join:
    backgroundColor: "{colors.court-teal}"
    textColor: "{colors.card}"
    rounded: "{rounded.control}"
    padding: "0 16px"
    height: "40px"
  chip-sport:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.chip}"
    padding: "8px"
  card:
    backgroundColor: "{colors.card}"
    rounded: "{rounded.card}"
    padding: "12px 12px 12px 16px"
  court-panel:
    backgroundColor: "{colors.court-teal}"
    textColor: "{colors.card}"
    rounded: "{rounded.panel}"
    padding: "20px"
  input:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    padding: "16px"
  slot-cell:
    backgroundColor: "{colors.card}"
    rounded: "{rounded.chip}"
    height: "48px"
  slot-cell-selected:
    backgroundColor: "{colors.court-teal}"
    textColor: "{colors.card}"
    rounded: "{rounded.chip}"
    height: "48px"
  day-tile:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    width: "60px"
    height: "72px"
  status-pill:
    typography: "{typography.pill}"
    rounded: "{rounded.pill}"
    padding: "4px 8px"
  nav-bar:
    backgroundColor: "{colors.card}"
    height: "68px"
---

# Design System: Play-Mate

## Overview
**Creative North Star: "Court Lines"**

Every screen reads like a court seen from above. The few surfaces that carry weight (the home booking panel, a match's header, the rewards total, the confirmation sheet, the sign-in door) are flat court-surface colour, crossed by thin white painted markings drawn for that sport. Everything else sits quietly on a cool teal-grey ground as white, hairline-bordered cards. The court is the only ornament; the content is laid out like a fixture list.

Colour carries meaning, not decoration: teal is the home court, and each sport owns one flat surface colour that follows it everywhere (selected chip, avatar tile, match panel, confirmation). Numbers that people scan (times, dates, prices, points) are set in tabular figures so they line up like a scoreboard. The system rejects gradient hero cards, glow, neon and emoji, and it uses no eyebrow labels above headings.

**Key Characteristics:**
- Flat court-colour panels with white court markings, never gradients or shadows.
- One surface colour per sport, reused across every place that sport appears.
- Cool teal-grey ground, white cards with 1px hairline borders, zero elevation.
- Fixture-style rows: time block, sport tile, title and venue, status, one action.
- Tabular figures on every time, date, price and points value.
- Destructive actions sit apart from everyday ones and confirm before acting.

## Colors
A cool, desaturated field with one deep teal and six flat sport surfaces; the only saturated colour on screen is a court.

### Primary
- **Court Teal** (#0F7A84): the home court and the primary action colour in light mode. Filled buttons, selected slot cells, selected day tile, the default court panel, the user's initials avatar, the wordmark. Deep enough to carry white text.
- **Brand Teal** (#13919F): the Material seed that derives the scheme's containers; not painted directly on large surfaces.
- **Night Court Teal** (#4FC3CC): primary in dark mode, where a lighter teal reads as the action colour on the near-black ground. Text on it flips to black.

### Secondary (sport surfaces)
- **Turf Green** (#2E7A4E): Football.
- **Hardwood Orange** (#B9622A): Basketball.
- **Clay Red** (#AE4F38): Tennis.
- **Sand Gold** (#C99A3F): Volleyball (light enough that its text resolves to black).
- **Padel Blue** (#2B5FAF): Padel.
- **Badminton Violet** (#684DAB): Badminton.
Any unknown sport falls back to Court Teal.

### Tertiary (status)
- **Good Green** (#1F6B44, night #6FD3A0): spots left, Joined, Hosting, Played.
- **Warn Amber** (#8A5A00, night #F2C26B): one spot left.
- **Error** (Material scheme error from the teal seed): Full, strikes, the under-an-hour reminder, and every destructive action.
- **Referee Yellow / Referee Red** (#F2C230 / #D7263D): used only for the strike cards, drawn as a referee's yellow and red cards.

### Neutral
- **Ground** (#F2F5F5, night #0B1315): scaffold, app bar, page background. Cool teal-grey, never cream.
- **Card** (#FFFFFF, night #142023): cards, inputs, chips, nav bar and rail, bottom sheets, dialogs, the Reserve bar.
- **Wells** (#E9EEEF / #E3E9EA / #DCE4E5; night #182629 / #1D2D31 / #243639): taken slot cells, other players' avatars, progress track.
- **Hairline** (#D5DEDF, night #2A3C40): every card border, divider, chip and input outline.
- **Ink** (#000000 on light, #FFFFFF on dark): all text; secondary text is ink at 72% opacity.

### Named Rules
**The Opposite Ink Rule.** Text is always black or white, whichever is opposite its background (`AppTheme.onColor`); no tinted body text, and secondary text is the same ink at 72%.

**The One Court Per Sport Rule.** A sport's surface colour is used for that sport everywhere and for nothing else; never use a sport colour as a generic accent.

## Typography
**Body and Display Font:** Roboto (the Material default; no custom family is declared, so iOS and macOS render the platform system face). Weight and tight negative tracking carry hierarchy; there is no second family.

### Hierarchy
- **Panel headline** (700, 26px, 1.15 line height, -0.6 tracking, tabular figures): the one large line inside a court panel (Book a court, match date, welcome). The rewards total scales this up to 44px / -1.5 tracking.
- **Headline** (700, 28px, -0.6 tracking): page titles via `PageHeader`.
- **Title** (700, 22px, -0.2 tracking): app bar titles, the profile name, the Reserve bar price. The wordmark is this role at 800 weight in Court Teal.
- **Section** (600, 16px): `SectionHeader` labels, 24px above and 8px below.
- **Row title** (700, 14px): match and game titles in fixture rows.
- **Body** (400, 14px) and **Body small** (400, 12px): venue lines and supporting copy in ink at 72%.
- **Label** (600, 14-15px): buttons and chips. Navigation labels are 12px, 700 when selected and 500 otherwise.
- **Figure** (700, 20px, 1.2, tabular): the time in a time block and the date number in a day tile.
- **Pill** (700, 12px, tabular): status pills.

### Named Rules
**The Scoreboard Rule.** Every time, date number, price and points value uses tabular figures (`AppTheme.tabular`).

## Layout
Pages scroll inside a standard padding of 16px sides, 8px top and 32px bottom (`pagePadding`). Spacing follows a 4px base with 8px rhythm: 4, 8, 12, 16, 20, 24, 32. List items stack with 8px gaps; groups are separated by section headers with 24px above and 8px below.

The shell switches on aspect ratio, not width: portrait uses a 68px bottom navigation bar, landscape uses a navigation rail with labels, the avatar at the top and the theme toggle at the bottom (overridable in settings). On the rail layout content is capped at 900px; match details cap at 720px and the sign-in column at 440px. Chip rows scroll sideways under 600px and wrap at 600px and wider.

The booking screen pins its one primary action in thumb reach: a card-coloured bar with a hairline top rule inset to the 16px content edges, summary on the left and Reserve on the right.

## Elevation & Depth
There are no shadows. Every card, app bar, nav bar, sheet and dialog sits at elevation 0 with the surface tint removed. Depth comes from tone (ground, then white card, then wells) and from 1px hairline borders. The court panel is the only colour field, and it stays flat.

**The Painted Floor Rule.** Hierarchy is made with surface colour and hairlines, never with shadow, blur or gradient fills.

## Shapes
Corners step up with the size of the surface: status pills 6px, chips and slot cells 8px, buttons, inputs, day tiles, nav indicators and snack bars 10px, cards 12px, court panels and dialogs 16px, bottom sheet top corners 20px. Sport tiles are squares rounded at 24% of their size (about 10px at 40px). Player avatars are circles. Strike cards are 20x28 rectangles at 3px, the one deliberately sharp shape.

Court markings are drawn by `CourtLinesPainter` as a top-down court inset 14px from the panel edge: 1.6px white strokes at 32% opacity, fading to about 7% on the left where text sits.

## Components
### Court Panel (signature)
*The court seen from above.* A flat surface in the sport's colour (or Court Teal), 16px radius, 20px padding, with that sport's markings behind the content. Text and icons inside take the opposite ink automatically. With `animate`, the markings draw in once over 900ms (ease-out expo); with reduced motion they appear complete. Used once per screen at most: home booking panel, match header, rewards total, confirmation sheet header, sign-in panel.

### Buttons
*Solid, squared, one per decision.* Filled: Court Teal, opposite ink, 48px minimum height, 20px side padding, 10px radius, 600 weight. Full-width decisive actions (Log in, Join match) grow to 52px. Inside a court panel the button inverts to white with Court Teal text. Outlined: hairline border, same shape. Text buttons: 48x48 minimum, used for See all, secondary links and Report. Disabled buttons use Material's muted fill.

### Chips
*Sport selectors that put on the court colour.* 8px radius, hairline border, card fill, sport icon in the sport colour. Selected: filled in the sport colour, border matches, label and icon in opposite ink, no checkmark.

### Cards and fixture rows
*Quiet white cards on the ground.* 12px radius, 1px hairline, no elevation, clipped ink ripples. A match row reads left to right: a 64px time block (12px day, 20px tabular time, 11px AM/PM), a 40px sport tile, title and venue with a spots pill, and a 72x40 Join button (or a Joined/Hosting pill). Padding 16 left, 12 elsewhere.

### Booking grid
*A venue-by-hour board.* Inside a card: a 120px venue column, then one equal-width 48px-tall cell per hour with 3px gutters and 8px radius. Open cells are blank card fill with a hairline; taken and passed cells are a well with a "Taken" or dash label; the selected cell fills with Court Teal and a check. Day tiles above are 60x72, 10px radius, weekday over a 20px tabular date, filled teal when selected.

### Status pills
*Small, tinted, tabular.* 6px radius, 4x8 padding, background is the tone colour at 12%, text 12px 700 in the tone colour, optional 14px icon.

### Inputs
Filled with card colour, 10px radius, hairline outline, 16px padding, focused border 2px Court Teal, leading outlined icon. Errors appear as a row with an error icon and error-coloured text below the field group.

### Navigation
Bottom bar 68px on card colour, no elevation; the selected destination gets a 10px-radius indicator of Court Teal at 14% and switches to the filled icon. The rail mirrors it. Tabs cross-fade over 220ms.

### Sheets and dialogs
Bottom sheets: card colour, drag handle, 20px top radius. The booking confirmation sheet leads with a court panel in the booked sport, then icon-led detail lines, a divider, email status and a full-width Done. Dialogs: card colour, 16px radius.

### Destructive actions
Leave, cancel, report and log out use the error colour as a text or outlined button, never a filled one in place; they sit apart from everyday actions (Report is pushed to the far end of the row from Complete, Log out stands alone 32px below the last section). Leaving or cancelling a match confirms in a dialog whose safe choice is a text button and whose destructive choice is an error-filled button.

## Do's and Don'ts
### Do:
- **Do** put a sport's court colour on everything that represents that sport: chip, tile, panel, confirmation.
- **Do** use tabular figures for every time, date number, price and points value.
- **Do** keep cards flat: card fill, 1px hairline (#D5DEDF light, #2A3C40 dark), 12px radius, elevation 0.
- **Do** derive text colour from the background with `AppTheme.onColor`, so Sand Gold and Night Court Teal get black text.
- **Do** keep one primary action per decision, in thumb reach on booking screens.
- **Do** separate destructive actions from everyday ones and confirm before removing a match.
- **Do** respect reduced motion: court markings render complete when animations are disabled.

### Don't:
- **Don't** use gradient hero cards, glow, neon, drop shadows or emoji.
- **Don't** add eyebrow or kicker labels above headings; a section header is the whole label.
- **Don't** use a cream or warm ground; the ground is cool teal-grey (#F2F5F5 / #0B1315).
- **Don't** use a sport colour as a generic accent, or Referee Yellow and Red outside the strike cards.
- **Don't** add ornament beyond the court markings, and don't draw markings at more than 32% white.
- **Don't** put more than one court panel on a screen.
