# XcodeGen `info.path` preflight fix

The app and ReplayKit upload extension must both use checked-in Info.plist files.

`project.yml` must contain these entries at the target level (siblings of `settings`):

```yaml
  YoujinMahjongAI:
    type: application
    platform: iOS
    # sources / dependencies / settings omitted here
    info:
      path: App/Info.plist

  YoujinBroadcastExtension:
    type: app-extension
    platform: iOS
    # sources / settings omitted here
    info:
      path: BroadcastExtension/Info.plist
```

Do not place `info.path` under `settings.base`. It is an XcodeGen target-level setting.
The repository preflight now checks both exact paths, confirms the files exist, parses their XML, and verifies that the extension plist contains `NSExtension`.

If Codemagic still reports that `info.path` is missing, the build is not reading this project root/version. Check the commit selected by the build, confirm `project.yml` and `scripts/validate_xcodegen_spec.rb` are at the repository root, and inspect the printed `root` and parsed paths in the step log.
