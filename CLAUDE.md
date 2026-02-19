# Project: Culinova

## Quick Reference
- **Platform**: iOS 26+
- **Language**: Swift 6.2
- **UI Framework**: SwiftUI
- **Architecture**: MVVM with @Observable
- **Persistence**: Core Data (programmatic NSManagedObjectModel)
- **LLM**: Apple Intelligence (FoundationModels + Vision)
- **Package Manager**: Swift Package Manager

## Project Structure
- `Culinova/` — App target (thin shell: CulinovaApp.swift, Assets)
- `CulinovaPackage/Sources/CulinovaFeature/` — All feature code
  - `App/` — Persistence.swift (Core Data stack)
  - `Models/` — NSManagedObject subclasses, ScannedItem, RecipeData
  - `Views/Scan/` — ScanView, ProcessingView, ValidationView
  - `Views/Inventory/` — InventoryListView, AddItemView, ProfileView
  - `Views/Browse/` — BrowseView, QuickTripCarousel, RecipeDetailView, FilterSheet
  - `ViewModels/` — ScanViewModel, InventoryViewModel, BrowseViewModel, etc.
  - `Services/` — VisionService, LLMService, InventoryService, RecipeService, MatchingEngine
  - `Resources/` — SeedRecipes.json
- `CulinovaPackage/Tests/` — Swift Testing unit tests

## Build & Test
- Build: `xcodebuild -project Culinova.xcodeproj -scheme Culinova -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.2' build`
- Test SPM package: `cd CulinovaPackage && swift test`
- Simulator: iPhone 17 Pro (iOS 26.2)

## Coding Standards
- Use `@Observable` (not ObservableObject)
- Use `@MainActor` on ViewModels and Services that touch Core Data
- Use `async/await` for all async operations
- Use `#if canImport(FoundationModels)` for LLM code
- Use Swift Testing (@Test, #expect) not XCTest
- Core Data model is programmatic (no .xcdatamodeld file)
- NSManagedObject subclasses are manual Swift files in Models/

## Design Doc
See: docs/plans/2026-02-19-culinova-design.md
