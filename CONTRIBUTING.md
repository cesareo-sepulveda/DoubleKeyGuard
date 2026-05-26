# Contributing

## Scope

DoubleKeyGuard is intentionally small. Changes should preserve the privacy model and keep the app local-only.

## Rules

- Do not add telemetry or analytics.
- Do not add network access.
- Do not store or log typed text.
- Do not add third-party dependencies unless explicitly requested.
- Keep the app readable and minimal.

## Development

Preferred CI-style build:

```bash
xcodebuild \
  -project DoubleKeyGuard.xcodeproj \
  -scheme DoubleKeyGuard \
  -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Pull requests

Please describe:

- The user-visible change
- Any permission-related implications
- Any privacy impact
- Whether the build command above was run
