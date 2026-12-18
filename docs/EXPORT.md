# Local exports

Use Godot 4.7.2 with exact-match export templates. The project is configured for landscape with the Mobile renderer and ships its offline catalog in the package.

## Android

The Android preset exports an arm64 debug APK. Point Godot's editor settings at your Android SDK and a supported JDK. Use your existing debug keystore.

```sh
mkdir -p builds
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
  --export-debug Android "builds/The Salvage Shop.apk"
```

For an authorized device, use `adb install -r "builds/The Salvage Shop.apk"`. The package identifier is `org.salvageshop.game`. Godot's debug template and debug key are sufficient for local QA.

## Desktop and iOS

Open the project in Godot on desktop, or select the macOS or Linux preset after installing the respective matching templates. The repository includes both desktop presets.

The project uses platform-neutral gameplay and UI with no Android plugins. An iOS application requires a local Xcode export/signing setup and physical validation.

## Verified local artifacts

| Artifact | Verification |
| --- | --- |
| [The Salvage Shop.apk](<../builds/The Salvage Shop.apk>) | Godot 4.7.2 debug export, arm64, API 24 minimum, API 36 target. Android v2 and v3 signatures, 16 KiB ZIP alignment, launcher declaration, landscape orientation, and bundled catalog verified. |
| [The Salvage Shop.pck](<../builds/The Salvage Shop.pck>) | Launched outside the source directory with Godot. Purchasing salvage, taking an order, and fitting an upgrade passed through the packaged interface. |

The Android SDK's AAPT2 reports a themed-icon resource warning from the stock debug template. The APK passed the signature, alignment, and binary manifest checks. No device was available for install and launch testing.

The desktop machine had Android and iOS templates. Standalone macOS and Linux executable exports require their matching templates. Use the data pack with an installed Godot build.

```sh
/Applications/Godot.app/Contents/MacOS/Godot \
  --main-pack "builds/The Salvage Shop.pck"
```
