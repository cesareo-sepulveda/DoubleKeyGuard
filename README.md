# DoubleKeyGuard

DoubleKeyGuard is a small macOS menu bar utility that reduces accidental duplicated keystrokes caused by keyboard bounce.

It listens for global `keyDown` events, compares the physical key code plus relevant modifier flags, and suppresses a second press when it arrives too quickly. The default threshold is `65 ms`, and the setting can be adjusted between `20 ms` and `300 ms`.

## Current distribution status

DoubleKeyGuard is currently an early experimental release.

- Source code is MIT licensed.
- Public binary builds are unsigned and not notarized by Apple.
- macOS may show security warnings when opening a downloaded build.
- For the safest path, review the source and build it locally with Xcode.

Unsigned build instructions are in [INSTALL_UNSIGNED.md](INSTALL_UNSIGNED.md).

## Privacy

DoubleKeyGuard is local-only by design.

- It does not store typed text.
- It does not log typed text.
- It does not upload keyboard data.
- It does not include analytics or telemetry.
- It does not use network access.

The debounce logic only relies on event timing, physical key code, selected modifier flags, and the autorepeat field.

## Why Accessibility permission is needed

The app uses a CoreGraphics event tap to filter accidental repeated `keyDown` events system-wide. macOS requires Accessibility permission for this behavior, and some versions may also require Input Monitoring.

If the app stops filtering after moving it to `/Applications`, re-enable it in:

- `System Settings -> Privacy & Security -> Accessibility`
- `System Settings -> Privacy & Security -> Input Monitoring`

For local development, App Sandbox should be disabled unless you intentionally implement a compatible entitlement strategy.

## Build from source

Open `DoubleKeyGuard.xcodeproj` in Xcode 15 or newer and run the `DoubleKeyGuard` scheme.

You can also build from the command line:

```bash
xcodebuild \
  -project DoubleKeyGuard.xcodeproj \
  -scheme DoubleKeyGuard \
  -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Usage

At launch, the app runs as a menu bar utility and does not open a main window by default.

The app only filters keys when its status says `Active`. If it says Accessibility permission is required, enable DoubleKeyGuard in `System Settings -> Privacy & Security -> Accessibility`, then restart the filter.

Available menu actions:

- Enable or disable filtering
- View the current threshold
- Increase threshold by `5 ms`
- Decrease threshold by `5 ms`
- Open the settings window
- Open privacy settings
- Restart the filter
- Quit

Recommended threshold range:

- `45-80 ms` for most bounce issues
- Start at `65 ms` and adjust from there
- Try higher values only if duplicates continue

## License

MIT. See [LICENSE](LICENSE).
