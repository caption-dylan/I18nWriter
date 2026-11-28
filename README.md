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

The output files (`I18nWriter.dmg` and `I18nWriter.zip`) will be located in the `Dist/` folder.

Generated app and archives are not tracked. Run the packaging script on macOS to regenerate them.
