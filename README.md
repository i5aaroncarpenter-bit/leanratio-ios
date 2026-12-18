# LeanRatio

Protein purity and macro tracker for iPhone. SwiftUI, SwiftData, and Swift Charts. No third-party dependencies and no network access.

- Bundle ID: `com.aaroncarpenter.leanratio`
- Team: `VG92ASP8W3` (automatic signing)
- Version: 1.0 (build 1)
- Deployment target: iOS 17, iPhone only

Open `LeanRatio.xcodeproj`. The project is generated from `project.yml` with XcodeGen and committed so `xcodebuild` does not need a setup step.

```bash
xcodebuild -project LeanRatio.xcodeproj -scheme LeanRatio \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' \
  -configuration Debug build test
```

Screenshots use a launch argument that is ignored unless it is passed explicitly:

```bash
xcrun simctl launch booted com.aaroncarpenter.leanratio --demo-screenshots --screenshot-tab score
```

`--screenshot-tab` accepts `score`, `today`, `compare`, or `library`.

Support and privacy pages live in `docs/`. Contact: carpenter_family@mac.com.
