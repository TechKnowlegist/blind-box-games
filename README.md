# Blind Box Games

Native SwiftUI iOS app: a collection of audio-first, accessible mini-games
for blind and low-vision players — inspired by *Dusk*, a game that was
discontinued and pulled from the App Store. This isn't affiliated with or a
copy of that app; it's an original recreation of the same idea (hidden,
haptic-findable mini-games) because a game that mattered went away.

## Games

- **Bubbles** — invisible bubbles drift around the screen. Drag a finger to
  search; haptic buzzing gets stronger the closer you are ("hot/cold"),
  nothing at all when you're far from any bubble. Lift your finger where you
  felt it, then tap that same spot to pop it — a plain lift doesn't pop by
  itself, it just marks where you want to confirm. Popping plays a short
  tone and a brief expanding ring at that spot (the only thing ever drawn —
  bubbles themselves never render). 30 seconds on the clock, +1 second per
  pop, a ticking warning under 5 seconds, and the final score is shown on
  screen and spoken aloud.

- **Tap Tap** — hear a random number (5–20), tap exactly that many times
  within 5 seconds. Off by even one, in either direction, ends the round.
- **Combination Lock** — rotate the phone to feel small clicks as you turn,
  a stronger click on the right spot; hold three seconds there, three times,
  as fast as you can. Uses relative device rotation, not the compass, so it
  needs no calibration.
- **Ping Pong** — flick the phone forward the instant you feel/hear the ball
  arriving to return it; the return window shrinks as your rally streak
  grows. Uses a sudden-acceleration "flick" detector, not a precise swing
  direction.
- **Echo Hallway** — an audio ping's pitch and echo delay tell you how close
  the wall ahead is; tap to step forward only when it sounds clear. Each
  successful step narrows the safe range for the next one.
- **Heartbeat** — hold still while a haptic heartbeat plays at a steady
  rhythm; tap the instant it speeds up. Tapping before the change ends the
  round instead of scoring — reaction time only counts after the real change.
- **Shell Game** — a ball starts in one of three zones (left/middle/right,
  by panned tone), then shuffles between them several times with panned
  move sounds; track it by ear and tap where it ended up.
- **Hoops** — a haptic/audio pulse swings from weak to strong and back on a
  steady cycle; tap right at its peak to make the shot. Each make shortens
  and speeds up the cycle for the next one.
- **Knock Back** — feel a short haptic rhythm play out, then tap it back —
  same number of taps *and* the same timing between them, not just the
  count. Each round the rhythm gets one tap longer.

More games get added to the menu over time — each new one is just a new
entry in `GameMenuView.swift`. Nothing else is currently planned beyond
these nine.

## Accessibility design

- The Bubbles play area uses iOS's **Direct Touch** accessibility feature
  (`.accessibilityDirectTouch`), so VoiceOver can stay ON the entire time —
  it passes raw drag/tap touches straight through on that one view instead
  of intercepting them, while the rest of the app (menus, buttons) stays
  normal VoiceOver-navigable.
- Every round starts with the controls explained out loud before it begins
  — Dusk's one well-documented weakness was unclear/missing instructions
  for its mini-games, so this always announces how to play before starting.
- The final score is both shown as large on-screen text and spoken aloud,
  for players with low vision as well as players with none.

## Why this repo has no `.xcodeproj` checked in

The project file is generated from [`project.yml`](./project.yml) by
[XcodeGen](https://github.com/yonaskolb/XcodeGen) — this was built without
access to a Mac to verify a hand-made project file opens cleanly, so it's
generated the same way both locally and in CI. See `SETUP.md`.

## CI

`.github/workflows/ios-ci.yml` builds the app on every push, using GitHub's
macOS runners — no Mac or Apple Developer account needed:

- Builds + boots it in the iOS Simulator and screenshots it, so there's
  always visual proof it runs.
- Builds a real, unsigned `.ipa` for an actual iPhone and publishes it (plus
  an AltStore "source" feed) to this repo's rolling `latest` GitHub Release,
  so it can be installed and updated on a real device via AltStore — free,
  no Mac, no $99/year Apple Developer Program. See `SETUP.md` for the full
  AltStore setup steps.
