# Installing the Unsigned Build

DoubleKeyGuard is currently distributed as source code and an experimental unsigned macOS build.

Unsigned means the app is not signed with an Apple Developer ID and is not notarized by Apple. macOS may warn that it cannot verify the developer. This is expected for the experimental build.

## Safer option

If you are comfortable with Xcode, build the app from source:

```bash
xcodebuild \
  -project DoubleKeyGuard.xcodeproj \
  -scheme DoubleKeyGuard \
  -configuration Debug \
  -destination 'platform=macOS' \
  build
```

## Installing the downloaded app

1. Download the release zip.
2. Unzip it.
3. Move `DoubleKeyGuard.app` to `/Applications`.
4. Right-click `DoubleKeyGuard.app` and choose `Open`.
5. Confirm the macOS security prompt.
6. Open `System Settings -> Privacy & Security -> Accessibility`.
7. Add and enable `/Applications/DoubleKeyGuard.app`.
8. Open DoubleKeyGuard and confirm it says `Active`.

If macOS still reports that Accessibility permission is required, remove DoubleKeyGuard from the Accessibility list, add `/Applications/DoubleKeyGuard.app` again, then restart the app.

## Optional quarantine removal

Some macOS configurations may keep blocking an unsigned downloaded app. Advanced users can remove the quarantine attribute:

```bash
xattr -dr com.apple.quarantine /Applications/DoubleKeyGuard.app
```

Only run this for software you trust. The preferred path is to review the source and build it yourself.

## Privacy reminder

DoubleKeyGuard does not store typed text, log typed text, upload keyboard data, use analytics, or use networking.
