# Wispershell Material design

Status: proposal
Scope: the visual language and feature scope for the Wispershell Quickshell desktop shell on Hyprland (NixOS flake first, later AUR and Niri).

This document sets the look and the feature scope. It does not pick code structure. Components follow the tokens below so that a theme change touches one place.

## Goals

- Material You feel: tonal surfaces, soft shapes, clear states.
- Colors come from the wallpaper through matugen, with a fixed fallback palette for when matugen is off.
- Heavy customisation: every token and module can be set in the user's Nix config.
- NixOS first: one clear settings model that never fights the GUI.
- Light gacha touches with Blue Archive inspiration. All art and sound are original or fan-made, never official Blue Archive assets.
- Dense enough for a desktop bar, calm enough for a lock screen.

## Feature scope

Features are tagged by how common they are in existing shells (see the feature wishlist artifact). Gap features are where Wispershell has room to stand out.

- Common: standard in several big shells, so Wispershell must match them.
- Rare: in one or two shells, or only partly done. Good to have.
- Gap: no shell covers it well. These are the differentiators.

Priority for v0.1 is Common features plus the NixOS settings model. Rare and Gap features follow in later milestones.

## Color

Palette roles follow Material 3 naming. matugen writes these roles from the wallpaper. Wispershell reads them as tokens.

| Role | Used for |
| --- | --- |
| `primary` / `onPrimary` | Active workspace, focused toggles, primary buttons |
| `primaryContainer` / `onPrimaryContainer` | Selected launcher row, active control-center tile |
| `secondary` / `secondaryContainer` | Secondary chips, slider track fill |
| `tertiary` / `tertiaryContainer` | Notification accents, media artwork tint |
| `error` / `errorContainer` | Battery critical, failed notification, rarity badge warnings |
| `surface` | Bar background, popups |
| `surfaceContainerLowest` to `surfaceContainerHighest` | Layered panels: bar, launcher, control center, cards |
| `onSurface` / `onSurfaceVariant` | Primary and secondary text |
| `outline` / `outlineVariant` | Dividers, input borders |
| `scrim` | Dimming behind lock screen and overlays |

Rules:

- Text must reach 4.5:1 against its surface. Generated palettes are checked at load time (contrast check, see Theming pipeline). A failed role falls back to the static palette.
- Never hard-code hex values in components. Use the token.
- Light and dark schemes both come from matugen. The user picks the mode; the default follows the wallpaper.
- Per-app color overrides sit on top of the generated palette (Rare).
- Seed presets (for example a Blue Archive cyan seed) are feed into matugen to produce a full Material 3 scheme (Gap).

## Surfaces and elevation

Material 3 uses tone, not heavy shadows, for elevation.

| Level | Surface token | Shadow | Example |
| --- | --- | --- | --- |
| 0 | `surface` | none | Bar background |
| 1 | `surfaceContainerLow` | 1 px soft | Bar islands, notification cards |
| 2 | `surfaceContainer` | 2 px soft | Control center, calendar popup |
| 3 | `surfaceContainerHigh` | 4 px soft | Launcher, power menu |
| 4 | `surfaceContainerHighest` | 8 px soft | Dialogs, lock-screen input |

- Shadows are optional and off by default on Hyprland blur setups, where the compositor already blurs.
- The bar may use a translucent `surface` (alpha 0.85 by default) so blur from Hyprland shows through.
- Game mode turns off blur and shadows (see Control center).

## Shape

Corner radius tokens:

| Token | Radius | Used for |
| --- | --- | --- |
| `shape.none` | 0 | Bar edge when docked full width |
| `shape.xs` | 4 px | Chips inside lists, badges |
| `shape.sm` | 8 px | Buttons, list rows |
| `shape.md` | 12 px | Cards, tiles |
| `shape.lg` | 20 px | Popups, launcher, control center |
| `shape.xl` | 28 px | Lock screen input, dialogs |
| `shape.full` | 999 px | Pills: workspace dots, toggles |

Bar islands use `shape.full` when floating, `shape.none` when docked. Shape morphing between these states is a Rare feature. The user sets the base shape in one option.

## Typography

Font families (user-overridable):

- Display and titles: `Google Sans Flex` if installed, else `Rubik`, else the system sans.
- Body and labels: `Roboto Flex`, else the system sans.
- Monospace (clock seconds, system stats, NixOS option paths): `JetBrains Mono`, else the system mono.

Type scale (size px / weight / line height):

| Token | Size / weight / line | Used for |
| --- | --- | --- |
| `display` | 48 / 400 / 56 | Lock-screen clock |
| `headline` | 28 / 400 / 36 | Control-center section titles |
| `title` | 18 / 500 / 24 | Notification titles, launcher group headers |
| `body` | 14 / 400 / 20 | Notification bodies, launcher results |
| `label` | 12 / 500 / 16 | Bar text, tile labels |
| `caption` | 11 / 400 / 14 | Timestamps, secondary hints |

Bar text uses `label`. Nothing in the bar goes above `body` size. Font scaling is a user option that multiplies every size (Accessibility).

## Motion and accessibility

- Standard easing for state changes: 200 ms, emphasized curve for enter and exit (300 ms).
- Reduced motion: one option sets all durations to 0 ms and disables the lock-screen shake. Every component must respect it.
- No animation on the bar clock tick; only on hover and state change.
- High-contrast palette: a built-in variant that raises contrast on `outline` and `onSurfaceVariant`.
- Font scaling: one multiplier applied to the whole type scale.

## Components

### Bar
- Modules: workspaces, active window title, clock, tray, audio, network, battery, notification count, status icons.
- Workspaces: pills. Active uses `primary`; occupied uses `secondaryContainer`; empty uses `outlineVariant` dots.
- Layout: left (workspaces, title), center (clock), right (tray and status). Islands on `surfaceContainerLow` with `shape.full` when floating.
- Per-monitor layouts (Rare): each monitor has its own module list, declared in Nix.
- Bar modules from plugins (Rare): plugin modules pinned by a lockfile.
- Gacha pull counter (Gap): a small counter in the bar that ticks up with the daily pull (see Gacha).

### Launcher
- Level 3 surface, `shape.lg`, centered, width 640 px by default.
- Search field on `surfaceContainerHighest`, `shape.sm`.
- Results: 56 px rows, `primaryContainer` for the selected row, `title` for name and `caption` for the path or description.
- Common: app search, calculator, prefix commands (for example `:wall` for wallpapers, `:theme`).
- Common: wallpaper and color-scheme switching from inside the launcher.
- Rare: file search and emoji search.
- Gap: NixOS option and nixpkgs package search. A result shows the exact option path to paste into a config.
- Gap: app rarity tiers (SSR, SR, R) based on how often the app is launched. Launching is a "pull" (see Gacha).

### Notifications
- Stack in the top-right corner, level 1 cards with `shape.md`.
- Urgency tint: normal uses `surfaceContainerLow`; critical uses `errorContainer` for the icon badge only.
- Each card has a dismiss action and an optional action row with `secondary` text buttons.
- Common: grouping by app, rich text, history, and keyboard navigation.
- Rare: per-app rules and scheduled Do Not Disturb.
- Rare: theme-driven notification sounds.
- Gap: a capped history. The stored backlog is pruned by default (for example 200 items or 14 days), so a large backlog never slows startup.

### Control center
- Level 2 panel, `shape.lg`, 360 px wide.
- Top: quick-toggle tiles (Wi-Fi, Bluetooth, Do Not Disturb, night light, audio devices, display). Active tile: `primaryContainer`, inactive: `surfaceContainerHighest`.
- Game mode toggle (Common): pauses notifications, disables blur and shadows, and can lower the bar opacity.
- Sliders for volume and brightness: track `secondaryContainer`, fill `primary`, handle `primary`.
- Media card: artwork tinted by `tertiary`.
- Rare: sortable, resizable Material 3 tiles.
- Gap: NixOS generation panel. Shows the current and pending generation, what changed, and a rollback action.
- Gap: daily login or focus streak card (see Gacha).

### Lock screen
- Full-screen `scrim` over a blurred wallpaper.
- Clock in `display` type, centered. Password field is a level 4 surface with `shape.xl`.
- Common: password plus fingerprint (fprintd) or face unlock (Howdy). Both are optional, and the password always works.
- Errors use `error` text under the field. No animation on wrong password beyond a single 120 ms shake, which reduced motion turns off.
- Rare: media controls and a calendar on the lock screen.
- Gap: a sensei card that shows the pull count and the daily login reward (see Gacha).

### Overview, OSD and cheat sheet
- Common: overview with live window previews.
- Common: on-screen display for volume and brightness.
- Common: keybind cheat sheet on a shortcut.
- Rare: screenshot and screen recorder with OCR.
- Rare: AI sidebar that talks to a local Ollama model. Off by default.

## Wallpaper and theming

- Common: a wallpaper picker that extracts a color scheme from the image.
- Rare: per-workspace or per-monitor wallpapers.
- Rare: time-of-day wallpaper and theme switching.
- Rare: live preview of a theme before applying it.
- Gap: theme packs shipped as Nix derivations. A theme is a flake input you can pin and roll back.

## Theming pipeline

1. matugen reads the wallpaper and writes a JSON palette with the roles above.
2. matugen templates write the palette for GTK, Qt, terminals and editors (Common).
3. Wispershell loads the JSON at start and on file change.
4. Contrast check on the text and surface pairs. Failed roles fall back to the static palette and show a warning in the control center (Rare).
5. Tokens are exposed to QML as singletons. Components never read the JSON directly.
6. The palette is also exported as Nix-evaluable data (Gap), so Stylix, NixOS modules and Home Manager read the same colors without a separate sync step.

Static fallback palette: to be chosen in a follow-up PR with the default Material baseline seed color.

## NixOS and settings model

Wispershell is NixOS first, so its configuration is a Nix module.

- Flake plus Home Manager module (Common).
- Typed options. A bad value fails evaluation.
- One merge rule (Gap): Nix defaults, then a user JSON file, and the GUI writes only that user file. Nix values are never overwritten by the GUI, which avoids the Nix-versus-GUI clash seen in other shells.
- Build-time schema check (Gap): a bad setting fails `nix flake check` rather than crashing the shell at login.
- NixOS pieces in the same module (Rare): greetd session, polkit agent, udev rules, and gaming defaults.
- VM test (Gap): a NixOS test boots the shell and checks that the bar and launcher come up.
- Plugin lockfile (Rare): plugins pinned to exact commits.
- Option `programs.wispershell.theme` takes a palette path, or `null` to use matugen output.

## Gacha and Blue Archive touches

No shell in the comparison does gacha, so this is an open area. Keep the feel light and optional, with an option to turn all of it off.

- Gap: gacha pulls for wallpapers and themes, with a pity counter that guarantees a rare after a set number of misses.
- Gap: rarity tiers (SSR, SR, R) for apps, wallpapers and themes, with a short animation on a new pull.
- Gap: daily login reward or focus streak, shown as a small card in the control center.
- Gap: sensei and student cards as quick-settings tiles.
- Gap: a short notification sound in a "voice line" style that the user creates or adds.
- Rare: Blue Archive colour presets (cyan and blue) through matugen seeds.
- All art, sound and names are original or fan-made. No official Blue Archive assets are shipped.

## Accessibility

- Gap-level basics done well: reduced motion, font scaling, and a high-contrast palette (see Motion and accessibility).
- Every control is reachable by keyboard.
- Lock screen works without a pointer.

## Open questions

- Should the bar default to floating islands or a docked full-width bar?
- Ship one font set, or only system fonts with an option to add the Google ones?
- Does Niri need its own blur and shadow notes, or does the same tone system cover it?
- Which Gap features go into v0.1, and which wait? Proposal: NixOS settings model, one merge rule, schema check, and capped notification history. The gacha set comes after v0.1.
- Should the gacha features be on by default, or off until the user opts in?
- Should the AI sidebar ship at all, given the local Ollama dependency?

## Next steps

1. Agree on this document and the v0.1 scope.
2. Build the token singleton and the static palette.
3. Build the bar with the workspace and clock modules to test the tokens end to end.
4. Add the NixOS module and schema check before the launcher.
