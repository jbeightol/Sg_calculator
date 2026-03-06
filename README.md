# Strokes Gained Calculator

A native iOS app (SwiftUI) that calculates strokes gained while you play golf, using GPS to automatically track shot positions.

## Features

- **GPS Shot Tracking** — Tap "Record Shot" and your position is captured automatically
- **Pin Placement** — Set pin position via satellite map tap or manual front/middle/back selection
- **Automatic Distance Calculation** — Distances between shots calculated from GPS coordinates
- **Full SG Breakdown** — Off the Tee, Approach, Around the Green, and Putting
- **PGA Tour Baselines** — Strokes gained calculated against PGA Tour average data
- **Round History** — View past rounds with detailed per-hole SG analysis
- **Export** — Export round data as CSV for further analysis

## Requirements

- iOS 17.0+
- Xcode 15.0+

## Getting Started

1. Open `StrokesGained/StrokesGained.xcodeproj` in Xcode
2. Select your iPhone as the build target
3. Build and run (Cmd+R)

> **Note**: If the generated `.xcodeproj` has issues, you can create a new Xcode project (iOS App, SwiftUI, SwiftData) and drag all the source files from `StrokesGained/StrokesGained/` into it.

## How It Works

**During a round:**
1. Start a new round and enter the course name
2. For each hole, set the pin position (map tap or manual)
3. Before each shot, tap "Record Shot" — GPS captures your location, then select your lie type
4. Navigate between holes with the arrow buttons
5. Tap "Finish" when done — strokes gained is calculated for every shot

**Strokes Gained Formula:**
```
SG = Expected_Strokes(before) - Expected_Strokes(after) - 1
```

Where expected strokes come from PGA Tour average data based on distance and lie type.

## License

MIT License — see LICENSE file for details.
