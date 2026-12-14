# Design system

How the app looks and the rules behind it, so new screens match the existing ones. The colours and fonts live in `lib/theme/`.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### 1. Colours

- [ ] The brand colours (`theme/app_colors.dart`): warm white `#FAF8F4`, sand `#EBE6DA`, light brown `#9F755C`, brown `#7B563D`, dark brown `#4E3B31`, gold `#FFB60A`, plus moon `#FFC857` and error red `#B0473A` (lighter `#F8BDB2` in dark mode). Show them as swatches with their role
- [ ] Light and dark palette (`theme/app_palette.dart`): which colour each role gets in each mode (background, surface, card, text, muted, accent, border, highlight, error). The brand sheet only defines light, so dark mode is our own design: explain the choices
- [ ] The rule in the code: widgets use `context.palette`, so they follow light / dark mode; `AppColors` only for fixed brand colours
- [ ] Contrast checked for text on each background, in both modes. Check what was measured

### 2. Typography

- [ ] The three fonts and what each is for (`theme/app_fonts.dart`): Cormorant Garamond for titles and big numbers, Manrope for body text and buttons, Montserrat for small labels, chips and navigation
- [ ] Sizes and weights used for titles, body, labels and buttons
- [ ] Why three fonts: Cormorant Garamond and Manrope from the clients' brand sheet; Montserrat from the clients' existing app

### 3. Components and patterns

- [ ] The reusable pieces in `widgets/common/` and what they're for: app bar, confirm dialog, icon picker, mascot, page dots, settings tile, messages
- [ ] Layout rules from the brand sheet: one primary action per screen, larger text, no endless feeds
- [ ] The bottom navigation bar and its custom shape (`widgets/navigation/`)
- [ ] The timer dial and block screen: the look of a running session

### 4. Icons and mascot

- [ ] The 30 icons users can pick (`models/app_icons.dart`), saved by key; keys must never be renamed
- [ ] The sheep mascot: when it appears and with which expression

### 5. Words

- [ ] Tone of voice from the brand sheet: calm, warm, clear. "Which small step fits today?", never "You failed". No promises about sleep
- [ ] Texts live in `lib/l10n/app_en.arb` and `app_nl.arb`; new text goes there, not in the code

### 6. Accessibility

- [ ] What was done and tested: contrast, larger text, screen reader labels. Check
