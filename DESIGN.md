---
name: Notes with Image and Location
description: Persian native Material 3 notes for offline use
colors:
  blue-seed: "#174E85"
rounded:
  card: "16dp"
  field: "16dp"
spacing:
  small: "8dp"
  medium: "16dp"
  inset: "18dp"
  page: "24dp"
---
# Design System

## Overview

**Creative North Star: "A quiet place for a remembered moment"**

Flutter Material 3 governs navigation, controls, typography and motion on Android. The user's pinned direction is navy, light blue and white; the implementation derives light and dark scheme roles from a single blue seed rather than fixing those three colors. Persian content reads right to left; measured coordinates read left to right. This document records the source implementation; native screenshots are unavailable in this environment.

## Colors

The seed token generates separate light and dark `ColorScheme`s in `AppTheme.build`. Surfaces use `surface` and `surfaceContainerLow`; text uses `onSurface` and `onSurfaceVariant`. Primary actions inherit Material's paired foreground/background roles. The launcher icon uses navy with a white note and blue pin.

**The Semantic Color Rule.** Resolve screen colors from the active scheme so the dark theme has its own contrast roles.

## Typography

Use Material `headlineMedium` for the home introduction and note detail title, `titleLarge` for cards and form sections, `bodyLarge` for note detail body and label/body roles for secondary copy. Headlines add bold weight. Note body uses a generous line height of 1.8. Font fallback is supplied by the platform; no font is downloaded at runtime.

## Layout

Page margins use the page token. Main content is centered with a maximum width of 760 logical pixels. Cards and filled fields use the inset token for internal padding. Home uses a single `CustomScrollView` with a scrollable header and note list; forms use `SingleChildScrollView` so validation fields stay mounted. Wrapping action groups accommodate Persian labels and increased text scale. System and IME insets are handled by Scaffold and SafeArea; usability under those conditions still requires native verification.

**The One Scroll Rule.** The home header scrolls with the results so search remains usable in short viewports.

## Elevation & Depth

Cards use elevation zero and a tonal container surface. Buttons, menus, dialogs and the FAB retain native Material state elevation and motion. No custom decorative shadows are introduced.

## Shapes

Cards, text fields and clipped photos share the rounded token. Filled, outlined and text buttons keep native Material shapes and minimum interaction sizing.

## Components

Note cards contain optional photo, title, optional excerpt, ID and optional location marker. Titles truncate after two lines and excerpts after three. One extended FAB creates a note. Search is a filled text field and sorting is a labeled text button. The editor groups text, photo and coordinates with wrapped outlined attachment actions and a filled save button. The app-bar menu offers system, light and dark modes; the selection is held in app state. Photos use cover framing in cards (180 logical pixels high) and the editor (240), with contain framing in details (300). Broken images render a readable fallback at 100 logical pixels high. Dialogs protect deletion and unsaved edits; floating snackbars communicate recoverable failures. Native Material widgets supply interaction states; no HTML/CSS previews are maintained for them.

## Do's and Don'ts

- Do use Material icons with accessible action tooltips.
- Do keep image and location optional.
- Do place latitude and longitude in an LTR text block.
- Don't replace native system Back behavior with an unrelated navigation model.
- Don't imply that mock widget rendering proves camera or GPS behavior.
