# Culinova - Design Document

**Date:** 2026-02-19
**Status:** Approved

## Overview

Culinova is an iOS app that helps users discover recipes based on what's in their kitchen. Users scan grocery receipts to build an inventory, then browse recipes ranked by how many ingredients they already have. Everything runs on-device using Apple Intelligence.

## Key Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Platform | iOS 26+ | Required for Apple Intelligence Foundation Models |
| Architecture | MVVM | Clean patterns, beginner-friendly, widely documented |
| Persistence | Core Data | Mature, battle-tested, good for relational data |
| LLM | On-device (Apple Intelligence) | Free, private, no API keys, offline-capable |
| Receipt OCR | Vision + Foundation Models | Vision extracts text, LLM structures it |
| Recipe source | Bundled JSON + LLM generation | Reliable base + creative generation |
| Ingredient matching | Percentage-based | Ranks recipes by % of ingredients user has |
| Project structure | Single-target monolith | Simplest for MVP; modular extraction later is straightforward |
| App architecture | Local-first hybrid | All local now, cloud sync as future addition |

## Navigation & Screen Structure

```
TabView
├── Scan Tab (camera icon)
│   ├── ScanView — camera/photo picker to capture receipt
│   ├── ProcessingView — loading state while LLM extracts items
│   └── ValidationView — editable list of extracted items, confirm button
│
├── Inventory Tab (list icon)
│   ├── InventoryListView — searchable list of all items, swipe to delete
│   ├── AddItemView (sheet) — manual add/edit form (name, quantity, unit)
│   └── ProfileSection — user info at top (future: badges)
│
└── Browse Tab (fork.knife icon)
    ├── BrowseView — recipe grid sorted by ingredient match %
    │   ├── FilterSheet — cuisine, meal type
    │   └── QuickTripCarousel — horizontal scroll of "≤3 ingredients away" recipes
    └── RecipeDetailView — full recipe with ingredients, instructions, match indicator
```

## Data Model (Core Data)

### InventoryItem
| Field | Type | Description |
|-------|------|-------------|
| id | UUID | Primary key |
| name | String | "Eggs", "Whole Milk" |
| quantity | Double | 6, 1.5 |
| unit | String | "count", "gallon", "oz", "lb" |
| category | String | "Dairy", "Produce", "Meat", "Pantry" |
| dateAdded | Date | When item was added |
| lastUpdated | Date | Last modification |

### Recipe
| Field | Type | Description |
|-------|------|-------------|
| id | UUID | Primary key |
| name | String | "Chicken Stir Fry" |
| cuisine | String | "Chinese", "Italian", "Mexican" |
| mealType | String | "Breakfast", "Lunch", "Dinner", "Snack" |
| instructions | String | Step-by-step text |
| imageURL | String? | Optional recipe photo |
| isGenerated | Bool | true if LLM-made, false if bundled |
| servings | Int | Number of servings |
| ingredients | [RecipeIngredient] | Relationship |

### RecipeIngredient
| Field | Type | Description |
|-------|------|-------------|
| id | UUID | Primary key |
| name | String | "chicken breast" |
| quantity | Double | 2.0 |
| unit | String | "lb" |
| recipe | Recipe | Back-reference |

### ScannedItem (Swift struct, not Core Data)
| Field | Type | Description |
|-------|------|-------------|
| name | String | Extracted item name |
| quantity | Double | Extracted quantity |
| unit | String | Extracted unit |
| category | String | Auto-classified category |

## Services & Data Flow

### Services
| Service | Responsibility |
|---------|---------------|
| VisionService | Wraps VNRecognizeTextRequest, returns extracted text from images |
| LLMService | LanguageModelSession for receipt parsing + recipe generation |
| InventoryService | Core Data CRUD for InventoryItem |
| RecipeService | Core Data queries for Recipe |
| MatchingEngine | Scores recipes against inventory by ingredient match percentage |

### Flow 1: Receipt Scan → Inventory
```
Receipt Image
  → VisionService.recognizeText(image) → raw OCR string
  → LLMService.parseReceipt(ocrText) → [ScannedItem] (structured output)
  → ValidationViewModel presents editable list
  → User edits/removes items, taps "Add to Inventory"
  → InventoryService.save(items) → Core Data
  → Navigate to Inventory tab
```

### Flow 2: Browse Recipes
```
User opens Browse tab
  → RecipeService.fetchAll()
  → MatchingEngine.score(recipes, against: inventory)
      → matchPercent = (matched / total) * 100
      → quickTrip = (total - matched) <= 3
  → Sort by matchPercent descending
  → QuickTripCarousel at top, full grid below
  → Filters applied in-memory
```

### Flow 3: LLM Recipe Generation
```
User taps "Generate Recipe"
  → LLMService.generateRecipe(from: inventoryItems, cuisine?, mealType?)
  → Foundation Models returns structured output
  → Preview in RecipeDetailView (isGenerated: true)
  → User taps "Save" → RecipeService.save(recipe)
```

### Ingredient Matching
Normalized string comparison (lowercased, trimmed) with contains-matching. "chicken" in inventory matches "chicken breast" in a recipe.

## Project Structure

```
Culinova/
├── App/
│   ├── CulinovaApp.swift
│   └── Persistence.swift
├── Models/
│   ├── Culinova.xcdatamodeld
│   ├── InventoryItem+Extensions.swift
│   ├── Recipe+Extensions.swift
│   └── ScannedItem.swift
├── Views/
│   ├── Scan/
│   │   ├── ScanView.swift
│   │   ├── ProcessingView.swift
│   │   └── ValidationView.swift
│   ├── Inventory/
│   │   ├── InventoryListView.swift
│   │   ├── AddItemView.swift
│   │   └── ProfileView.swift
│   └── Browse/
│       ├── BrowseView.swift
│       ├── QuickTripCarousel.swift
│       ├── RecipeDetailView.swift
│       └── FilterSheet.swift
├── ViewModels/
│   ├── ScanViewModel.swift
│   ├── ValidationViewModel.swift
│   ├── InventoryViewModel.swift
│   ├── BrowseViewModel.swift
│   └── RecipeDetailViewModel.swift
├── Services/
│   ├── VisionService.swift
│   ├── LLMService.swift
│   ├── InventoryService.swift
│   ├── RecipeService.swift
│   └── MatchingEngine.swift
└── Resources/
    ├── SeedRecipes.json
    └── Assets.xcassets
```

## Error Handling

| Scenario | Handling |
|----------|---------|
| Camera permission denied | Settings deep-link prompt |
| OCR returns empty text | "Couldn't read receipt" message + retry/manual add |
| LLM fails to parse | Show raw OCR text in validation list for manual cleanup |
| Duplicate items on scan | Flag during validation: "Already in inventory - update quantity?" |
| Empty inventory | Browse shows prompt to scan or add items |
| No high-match recipes | Still show all recipes sorted by %, display "7/10 ingredients" |
| Quick Trip carousel empty | Hide the section |
| Apple Intelligence unavailable | Alert explaining requirement; disable scan/generate, app still works as manual inventory + recipe browser |
| LLM generates bad recipe | User doesn't tap Save; preview only |
| Core Data save failure | Retry once, then error toast |

## MVP Scope

### In Scope
- Receipt scanning: camera/photo picker → Vision OCR → Foundation Models parsing
- Editable validation step before adding to inventory
- Inventory list with search, manual add/edit/delete
- ~50-100 bundled seed recipes (JSON)
- Percentage-based recipe matching against inventory
- Browse grid sorted by match %, cuisine + meal type filters
- Quick Trip carousel (≤3 ingredients away)
- Recipe detail view with ingredients + instructions
- LLM recipe generation from current inventory
- Fully on-device, no network required

### Out of Scope (Future)
See: [Future Roadmap](#future-roadmap)

## Future Roadmap

Features explicitly deferred from the MVP, preserved here for future reference.

### High Priority (Next After MVP)
- **Expiration dates on inventory items** — Track when items expire, enable "use it before it spoils" sorting in Browse
- **Macro/nutrition data** — Add calories, protein, carbs, fat to Recipe model; enable macro-based filtering in Browse
- **Unit conversion system** — Convert between oz, cups, lb, grams, etc. for smarter quantity matching

### Medium Priority
- **User accounts / cloud sync** — Hybrid architecture is already designed for this; add CloudKit or custom backend
- **Shopping list generation** — From recipe detail, generate a list of missing ingredients
- **Fuzzy/synonym ingredient matching** — "cheddar" matches "cheese", "ground beef" matches "beef". Could use the LLM for semantic matching
- **Badges for recipes made** — Gamification: track which recipes user has cooked, award badges for milestones (10 recipes, tried 5 cuisines, etc.)

### Lower Priority
- **Recipe sharing** — Share recipes with other Culinova users or export as text/PDF
- **iPad / Mac support** — Adaptive layouts for larger screens
- **Recipe photos** — Camera integration to photograph finished dishes
- **Meal planning** — Weekly meal planner using inventory + recipes
- **Pantry analytics** — Track spending patterns, most-used ingredients, waste reduction stats

## Quick-Start Implementation Plan

A high-level ordering for building the MVP. Each phase builds on the previous.

### Phase 1: Project Setup & Core Data
1. Create Xcode project (iOS 26, SwiftUI)
2. Set up Core Data stack (Persistence.swift, .xcdatamodeld)
3. Define InventoryItem, Recipe, RecipeIngredient entities
4. Create seed recipe JSON and write a seeding function

### Phase 2: Inventory (Manual)
1. Build InventoryListView with search and swipe-to-delete
2. Build AddItemView sheet for manual add/edit
3. Create InventoryViewModel + InventoryService
4. Wire up Core Data CRUD

### Phase 3: Receipt Scanning
1. Build ScanView with camera/photo picker
2. Implement VisionService (VNRecognizeTextRequest)
3. Implement LLMService for receipt parsing (LanguageModelSession + structured output)
4. Build ValidationView with editable list
5. Wire up ScanViewModel to orchestrate the full flow
6. Handle Apple Intelligence unavailability gracefully

### Phase 4: Browse & Matching
1. Build MatchingEngine (percentage-based scoring)
2. Build BrowseView with recipe grid sorted by match %
3. Build QuickTripCarousel (≤3 ingredients away)
4. Build FilterSheet (cuisine, meal type)
5. Build RecipeDetailView
6. Create BrowseViewModel to tie it together

### Phase 5: Recipe Generation
1. Extend LLMService with generateRecipe function
2. Add "Generate Recipe" entry point in BrowseView
3. Preview generated recipe before saving
4. Save with isGenerated: true flag

### Phase 6: Polish
1. Tab bar setup with icons
2. Empty states for all screens
3. Error handling and edge cases
4. App icon and launch screen
