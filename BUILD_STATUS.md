# Build Status

## Integrated in this package
- Explicit XcodeGen `info.path` for the app and ReplayKit broadcast extension.
- Checked-in app and extension Info.plist files.
- Strict preflight that reports the actual project root and parsed plist paths, verifies all source directories, parses plist XML, and checks the extension `NSExtension` dictionary.
- Codemagic workflows run validation and XcodeGen from `$CM_BUILD_DIR`.

## Verified in this environment
- Python repository-layout preflight.
- Ruby/Psych XcodeGen YAML preflight.
- App and extension plist XML parsing.
- ZIP archive integrity.

## Not verified here
- XcodeGen project generation on macOS.
- Xcode simulator build / unit tests.
- Installation on a physical iPhone and ReplayKit screen-capture flow.
- Apple signing and IPA export.

A successful static preflight is not a successful iOS build. Use the Codemagic simulator workflow first, then the signed IPA workflow after configuring Apple signing.
