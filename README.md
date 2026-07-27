# Creature

A fitness Tamagotchi for iOS. Feed your creature the right number of
calories, keep up your cardio and strength training, and watch it get
toned — overeat and it gets fat, undereat and it gets frail, skip training
and it goes skinny-fat. Stay toned long enough and you unlock new creatures.

Everything lives in `CreatureApp/`. This was built without access to a Mac —
it hasn't been compiled or run in Xcode, so treat first build as a debugging
pass, not a guarantee.

## What's included

- **Creature simulation** — `CreatureConditionEngine` turns a rolling 7-day
  window of food and exercise logs into two continuous axes (over/under-eating,
  and training consistency), which drive both a `BodyCondition` label
  (Frail / Skinny-fat / Toned / Overweight) and the creature's rendered shape.
- **Calorie & macro targets** — `CalorieCalculator` uses the Mifflin-St Jeor
  equation (BMR × activity multiplier × goal adjustment) and splits the result
  into protein/carb/fat targets.
- **Food logging** — a free curated local database (`LocalFoodDatabase`) for
  manual search, plus two premium features gated behind a paywall:
  - **Barcode scanning** via `VisionKit`'s `DataScannerViewController`, looked
    up against the free [Open Food Facts](https://world.openfoodfacts.org) API
    (no API key needed).
  - **AI meal estimation** — describe a meal in plain English and get a
    nutrition estimate back. Ships with `MockAIFoodEstimationService` so the
    flow works out of the box; see "Wiring up real AI estimation" below.
- **Exercise logging** — strength/cardio/mobility sessions with a MET-based
  calorie burn estimate.
- **Creature collection** — a squirrel by default, with rabbit/fox/owl/wolf/
  dragon unlocking at 7/14/21/30/60 consecutive toned days
  (`CreatureSpecies.unlockRequirementDays`, enforced by `UnlockManager`).
- **Paywall & subscriptions** — StoreKit 2 (`StoreManager`) with a monthly and
  yearly auto-renewing subscription, plus a `Configuration.storekit` file for
  local testing in the simulator without touching App Store Connect.
- **Persistence** — SwiftData (`Creature`, `UserProfile`, `FoodEntry`,
  `ExerciseEntry`).
- **Unit tests** — `CreatureAppTests` covers the calorie math and the body
  condition / streak / unlock logic (pure logic, no UI).

## Opening the project

The Swift source is here, but there's no `.xcodeproj` checked in — generate
one with [XcodeGen](https://github.com/yonaskolb/XcodeGen) so the project file
never goes stale relative to the file tree:

```sh
brew install xcodegen
cd CreatureApp
xcodegen generate
open CreatureApp.xcodeproj
```

Requires Xcode 15+ (iOS 17 SDK) since the app uses SwiftData, the
`@Observable` macro, and `AnyShape`.

To test the paywall locally: in Xcode, `Product > Scheme > Edit Scheme >
Run > Options`, set **StoreKit Configuration** to
`Configuration/Configuration.storekit`. This lets you purchase, cancel, and
restore subscriptions entirely in the simulator.

## Wiring up real AI meal estimation

`AIFoodDescribeView` uses `MockAIFoodEstimationService` by default so the
premium AI flow is demoable without any backend. For production:

1. Stand up a small backend endpoint that accepts `{"description": "..."}`
   and calls an LLM (e.g. the [Claude API](https://docs.anthropic.com)) to
   return JSON matching `NutritionInfo`'s fields.
2. Point `AppConfig.aiNutritionEndpoint` at it.
3. Swap `MockAIFoodEstimationService()` for `ClaudeFoodEstimationService()` in
   `AIFoodDescribeView`.

**Never embed an LLM API key directly in the client app** — anything shipped
in an app binary can be extracted. The backend proxy holds the key; the app
only ever talks to your own endpoint.

## Before submitting to the App Store

- Add a real 1024×1024 app icon to `AppIcon.appiconset` (only a placeholder
  `Contents.json` is checked in).
- Create the two auto-renewable subscriptions in App Store Connect with
  product IDs matching `ProductID.premiumMonthly` /
  `ProductID.premiumYearly` (`com.creatureapp.premium.monthly` /
  `.yearly`), in a subscription group, with pricing and localized
  descriptions.
- Set a real `PRODUCT_BUNDLE_IDENTIFIER` and development team in
  `project.yml` (or in Xcode's Signing & Capabilities tab) matching your
  Apple Developer account.
- Write a privacy nutrition label covering: health/fitness data (calories,
  weight, exercise — stored locally via SwiftData, not transmitted unless you
  add the AI backend), and camera access (used only for barcode scanning,
  no images stored).
- If you wire up the AI backend, add a privacy policy URL describing what's
  sent to it (meal descriptions only, no PII by default).
- Test on a physical device — `DataScannerViewController` (barcode scanning)
  does not work in the Simulator; `BarcodeScannerView` shows a fallback
  message there instead of crashing.

## Project layout

```
CreatureApp/
  project.yml                     XcodeGen project spec
  Configuration/Configuration.storekit
  CreatureApp/
    App/                          App entry point
    Models/                       SwiftData models + plain structs/enums
    Engine/                       Calorie math, body-condition simulation, unlocks
    Persistence/                  SwiftData ModelContainer
    Services/                     Food database, barcode lookup, AI estimate, StoreKit
    Views/
      Root/ Onboarding/ Home/ Logging/ Stats/ Creatures/ Paywall/ Settings/
    Resources/Assets.xcassets/
  CreatureAppTests/                Unit tests for Engine logic
```
