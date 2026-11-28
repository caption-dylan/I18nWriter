# I18nWriter

A native macOS Swift/SwiftUI conversion of the LanguageI18ns tool.

## Requirements
- macOS 14.0+
- Swift 5.9+

## How to Run
1. Open the directory in Xcode OR
2. Run via terminal:
   ```bash
   swift run
   ```

## Features
- Individual Internationalization Page
- Directory-based Internationalization Page
- Specific Language Extraction & Assembly
- Shared settings page for project root, prompt template and target languages (persisted using AppStorage)
- Clear translation data without clearing the selected project or directory

## Packaging
To build the Release version, create a DMG installer, and a zip archive, run the included script:

```bash
chmod +x build_dmg.sh
./build_dmg.sh
```

All packaging outputs are located in `Dist/`:

- `Dist/I18nWriter.app`
- `Dist/I18nWriter.dmg`
- `Dist/I18nWriter.zip`

Each packaging run uses an isolated `Dist/.packaging.*` working directory for the Swift build, staging, temporary disk image, mount point and icon script. It is removed automatically on exit (unless the temporary volume cannot be detached safely). A successful run also removes the legacy generated `I18nWriter.app` from the project root.

Generated app and archives are not tracked. Run the packaging script on macOS to regenerate them.
