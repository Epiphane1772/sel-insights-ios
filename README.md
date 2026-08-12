# SEL Insights for iOS

Native SwiftUI client for [SEL Insights](https://selinsights.selconsulting.io). The app uses the production site's secure, server-owned authentication, Scotty, Stripe Checkout, analysis, receipt, and account flows inside a persistent `WKWebView`, wrapped in native navigation and connectivity controls.

## Requirements

- Xcode 26+
- iOS 17+
- XcodeGen (`brew install xcodegen`)

## Open and run

```sh
xcodegen generate
open SELInsights.xcodeproj
```

Choose an iPhone or iPad simulator and press Run. No API keys or credentials are stored in the app.

## Tests

```sh
xcodebuild test -project SELInsights.xcodeproj -scheme SELInsights -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```
