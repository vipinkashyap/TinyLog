# TinyLog

A voice-first baby tracker for iOS. Log feeds, diapers, and sleep using Siri - no need to open the app.

[![Demo Video](https://img.youtube.com/vi/ew5-pydxXPY/0.jpg)](https://youtube.com/shorts/ew5-pydxXPY)

## Why TinyLog?

When you're holding a baby at 3 AM, the last thing you want is to fumble with an app. TinyLog is built for **voice-first logging**:

- "Baby just ate in TinyLog" - Siri handles the rest
- "Log poo in TinyLog" - done in 2 seconds
- "How's baby doing in TinyLog" - get a quick summary

## Features

### Voice Logging via Siri
- **Feeds**: Log formula or breast milk with amounts in oz or ml
- **Diapers**: Track pee, poo, or mixed
- **Sleep**: Start and end sleep sessions
- **Insights**: Get summaries for today, yesterday, or the past week

### Two Logging Styles

**Conversational** (when you don't have all details):
```
"Baby just ate in TinyLog"
→ Siri: "What did baby have?"
→ You: "4 oz formula"
→ Siri: "Got it! 4 oz formula logged"
```

**Direct** (when you know exactly what to log):
```
"Log 4 oz formula in TinyLog"
→ Siri: "Got it! 4 oz formula logged"
```

### In-App Features
- Dashboard with today's summary and stats
- History views for feeds, diapers, and sleep
- Edit any entry by tapping
- Weekly and monthly averages
- Swipe to delete

## Quick Start

1. Install TinyLog on your iPhone
2. Open the app once (this registers Siri shortcuts)
3. Start logging with voice!

**Most common commands:**
- "Baby just ate in TinyLog"
- "Diaper change in TinyLog"
- "Baby sleeping in TinyLog"
- "Baby awake in TinyLog"
- "How's baby doing in TinyLog"

See [CHEATSHEET.md](CHEATSHEET.md) for everyday commands or [SIRI_COMMANDS.md](SIRI_COMMANDS.md) for the complete reference.

## Requirements

- iOS 17.0+
- iPhone with Siri enabled

## Technical Details

- **SwiftUI** for the interface
- **SwiftData** for persistence
- **AppIntents** for Siri integration
- No cloud sync (all data stays on device)
- No accounts or sign-up required

## Project Structure

```
TinyLog/
├── Models/
│   ├── FeedLog.swift      # Feed tracking model
│   ├── DiaperLog.swift    # Diaper tracking model
│   └── SleepLog.swift     # Sleep tracking model
├── Views/
│   ├── ContentView.swift      # Tab bar
│   ├── DashboardView.swift    # Main dashboard
│   ├── FeedHistoryView.swift  # Feed history + edit
│   ├── DiaperHistoryView.swift # Diaper history + edit
│   └── SleepHistoryView.swift  # Sleep history + edit
├── Intents/
│   ├── LogFeedIntent.swift     # Direct feed logging
│   ├── LogDiaperIntent.swift   # Direct diaper logging
│   ├── QuickFeedIntent.swift   # Conversational feed + status checks
│   ├── SleepIntents.swift      # Sleep start/end
│   ├── GetInsightsIntent.swift # Summary/insights
│   └── TinyLogShortcuts.swift  # All Siri phrase registrations
└── TinyLogApp.swift       # App entry point
```

## Building

```bash
# Build for device
xcodebuild -scheme TinyLog -configuration Debug \
  -destination 'generic/platform=iOS' \
  -derivedDataPath ./build build

# Install on connected device
xcrun devicectl device install app \
  --device <DEVICE_ID> \
  ./build/Build/Products/Debug-iphoneos/TinyLog.app
```

## License

MIT
