# Android device verification checklist

These checks require a real Android device or a working emulator. Unchecked items are not claimed as passed. Use synthetic demo notes only; never commit personal images, notes or coordinates.

- [ ] Install release APK and open on Android API 24+.
- [ ] Empty list and new-note action; title whitespace validation.
- [ ] Create text-only note; force-stop and reopen; confirm persistence.
- [ ] Search title and body in Persian and Latin; clear search; sort both directions.
- [ ] Gallery photo, picker cancellation, preview, replacement and removal.
- [ ] Camera photo, back/cancel, denied access and absent camera application.
- [ ] Save photo note, restart and verify the image still opens.
- [ ] Abandon edits after choosing a replacement; confirm committed original remains.
- [ ] Force low-memory activity/process death while picker is open; recover the returned image.
- [ ] GPS disabled, deny permission once, permanently deny, return from settings, approximate location and 25-second timeout.
- [ ] Capture current location, update it, remove it, save and reopen.
- [ ] Launch external map; test browser fallback and absence of compatible applications.
- [ ] Edit note and reopen details; cancel deletion, then confirm deletion.
- [ ] Missing image file displays fallback; low-storage save failure leaves the editor available for retry.
- [ ] Light and dark themes, system theme, 1.3x text, compact landscape and visible search keyboard.
- [ ] Android Back on editor prompts for unsaved changes; repeated Save taps cannot duplicate notes.
- [ ] Remove a note with photo; verify no referenced photo is removed by startup cleanup.

Capture native screenshots via `adb exec-out screencap -p`, with no personal data, only after the app actually runs. Host widget tests do not replace these hardware checks.
