# Privacy

DoubleKeyGuard exists to reduce accidental duplicate keystrokes while preserving user privacy.

## What the app does

- Intercepts global `keyDown` events through a CoreGraphics event tap
- Compares physical key code, selected modifier flags, autorepeat state, and event timing
- Suppresses accidental rapid duplicates

## What the app does not do

- It does not capture or store typed text
- It does not log typed text
- It does not upload keyboard data
- It does not use analytics or telemetry
- It does not use networking
- It does not capture screenshots

## Persistence

The app persists only:

- Filter enabled or disabled
- Threshold value in milliseconds

The app does not persist:

- Keystrokes
- Characters
- Key history
- Passwords
- Event logs
