# search_bar

A Flutter autocomplete search bar application.

## Optimized Release Build

Build the smallest, fastest APK for Android 9+ devices:

```bash
flutter build apk --release \
  --target-platform android-arm64 \
  --split-debug-info=build/debug-info \
  --tree-shake-icons
```

| Flag | What it does |
|------|-------------|
| `--target-platform android-arm64` | Builds only for 64-bit ARM (all Android 9+ devices) |
| `--split-debug-info=build/debug-info` | Strips debug symbols — ~40% smaller APK |
| `--tree-shake-icons` | Removes unused Material icons (1.6MB → ~1.7KB) |

To install on a connected device after building:

```bash
flutter install
```

## Android Build Configuration

The following optimizations are already set in `android/app/build.gradle.kts`:

- **`minSdk = 28`** — Targets Android 9 (Pie) and above, dropping support for older devices
- **`abiFilters = ["arm64-v8a"]`** — Only includes 64-bit ARM native libraries (all Android 9+ phones are 64-bit)
- **`isMinifyEnabled = true`** — Enables R8 code shrinking to remove unused Java/Kotlin code
- **`isShrinkResources = true`** — Strips unused resources from the APK
- **`proguard-rules.pro`** — Custom ProGuard rules to keep Flutter engine classes and suppress Play Core warnings

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
