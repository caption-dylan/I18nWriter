# switchNative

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
- Persistent settings using AppStorage (native macOS defaults)

## Packaging
To build the Release version, create a DMG installer, and a zip archive, run the included script:

```bash
chmod +x build_dmg.sh
./build_dmg.sh
```

The output files (`switchNative.dmg` and `switchNative.zip`) will be located in the `Dist/` folder.
