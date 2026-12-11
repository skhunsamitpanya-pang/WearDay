# WearDay

Native iOS version of the "Digitaler Kleiderschrank – KI-Stylistin" web app: a digital
wardrobe with an on-device stylist that puts together outfits from your clothes.

Built with SwiftUI and Liquid Glass (iOS 26). It runs completely offline: no backend,
no network calls. On first launch the app generates a demo wardrobe of about 70
pieces, 10 outfits and a few calendar entries.

## Getting started

Requirements: **Xcode 26 or newer**, iOS 26+ (simulator or device).

```bash
git clone git@github.com:skhunsamitpanya-pang/WearDay.git
open WearDay/WearDay.xcodeproj
```

Pick an iPhone simulator and press **Run** (⌘R). The simulator needs no signing setup.

### Running on your own iPhone

1. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` (this file is git-ignored).
2. Fill in your own `DEVELOPMENT_TEAM` (Xcode › Settings › Accounts) and a unique
   `BUNDLE_ID_PREFIX` such as `com.yourname`.
3. Select your device in Xcode and press Run.

## Features

| Tab | What it does |
| --- | --- |
| **Stylistin** | Today's outfit board. Swipe or use ‹ / › to cycle through items of exactly the same kind, "✨ KI ersetzen" swaps a single piece, "Im Schrank wählen" picks one from the wardrobe. Weather and occasion drive the suggestions. |
| **Schrank** | Wardrobe grid with search, category filters, sorting, favorites and item details. |
| **+** | Add a piece with a live preview. Choosing a photo lets the on-device "AI" estimate its color. |
| **Outfits** | Saved looks as flat-lay cards: favorite, plan, mark as worn, or open them in the stylist. |
| **Kalender** | Month view of planned outfits with fake weather per day. |

### Outfit rules (from the original spec)

1. **Same kind only:** ‹ / › never switches between kinds. Jeans switch to other trousers, never to a skirt.
2. **No duplicates:** items already worn in another slot are skipped.
3. **Single-slot swap:** "Im Schrank wählen" and "KI ersetzen" change only that one slot.
4. **Slot header:** kind plus counter, e.g. `HOSE · 2/2`.

They live as pure functions in `WearDay/Core/Logic/OutfitRules.swift` and are covered by
`WearDayTests/OutfitRulesTests.swift`.

## Architecture

MVVM with use cases and dependency injection, built so that features can be added and
removed quickly.

```
WearDay/
├── App/              App shell: DI container, feature registry, router, tab bar
├── Core/             No SwiftUI, no SwiftData
│   ├── Models/       Plain value types (ClothingItem, Outfit, …)
│   ├── Logic/        Pure rules and scoring (OutfitRules, StyleScoring)
│   ├── Repositories/ WardrobeRepository protocol + observable WardrobeStore
│   ├── Services/     Protocols + offline implementations (stylist, weather, photos)
│   └── UseCases/     One small struct per action (SaveOutfitUseCase, …)
├── Data/             SwiftData persistence and the demo-data generator
├── DesignSystem/     Theme, typography, shared components, garment illustrations
└── Features/         One folder per feature: Screen + ViewModel + *Feature.swift
```

- **Use cases** are small structs with a `callAsFunction`, e.g. `planOutfit(outfitID, on: day)`.
  They receive their dependencies through `init`, and `AppContainer` hands them out.
  They are the only place where data changes.
- **WardrobeStore** is the observable read model. View models read from it, and use cases write through it
  to the `WardrobeRepository` (SwiftData by default, in-memory for previews).
- **View models** (`@Observable`) get exactly the use cases they need through `init`. The
  wiring happens in each feature's `*Feature.swift`.
- **Features never import each other.** Navigation between features goes through `AppRouter`, which
  hides links to features that aren't registered.

### Removing (or adding) a feature

1. Delete its line in `App/FeatureRegistry.swift`.
2. Delete its folder in `Features/`.

That's it: the tab bar, router and cross-feature buttons adapt automatically. To add a feature,
create a folder with a `FeatureDescriptor` and register it.

## Customizing

- **Fonts:** the design uses Cormorant Garamond and Karla. Drop their `.ttf` files into
  `WearDay/Resources/Fonts/` and they are picked up automatically. Without them the app falls back
  to Apple's New York and SF Pro.
- **Demo data:** edit `Data/SampleData/SampleDataGenerator.swift`. In the app, use the menu
  on the Schrank tab › *Demo-Daten …* to regenerate or wipe all data.
- **Stylist:** `LocalStylistEngine` is a heuristic stand-in. Implement `StylistEngine` to plug in
  a real model.

## Project file

`WearDay.xcodeproj` is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from
`project.yml` and is committed, so you don't need XcodeGen to build. Source folders are synced
folders, so new files added in Xcode or Finder are included automatically. Run `xcodegen generate`
only after changing `project.yml`.

## Claude Code

`.mcp.json` registers Xcode's built-in MCP server (`xcrun mcpbridge`, Xcode 26.3+), so Claude Code
can build and inspect the project through Xcode.
