# Spotbook

**Team Members:** Sirasit (Pum) Thitirattanakorn (solo)

## Project Overview

A map-first iOS journal for saving and revisiting personal spots (cafes, viewpoints, hidden gems) with a photo, notes, and your own rating. No public reviews, no clutter. Just your places.

Built with SwiftUI, MapKit, CoreLocation, PhotosUI, and SwiftData. iOS 17+.

## Must-Have Features

- **Map View:** All saved spots as color-coded pins by category, plus the user's location (`MapKit`, `CoreLocation`).
- **Add / Edit Spot:** Set location from current GPS or address search (`MKLocalSearch`). Add a photo (`PhotosPicker`), title, category, 1 to 5 rating, and notes.
- **Local Persistence:** Spots and photos stored offline with `SwiftData`.
- **Search & Filter List:** Search by title, notes, or address. Filter by category. Sort by newest, rating, or name. Swipe to delete.
- **Spot Detail:** Hero photo, rating, neighborhood/address, notes, map preview, and walking directions in Apple Maps.

## Nice-to-Have Features

- Cloud sync and shared lists with Firebase
- Route / walk logging between spots
- Custom pin colors and icons per category

## Wireframes

```
 Map (Home)                 Spots List                 Spot Detail                Add / Edit Spot
+----------------------+   +----------------------+   +----------------------+   +----------------------+
| My Spots          +  |   | (≡)  Spots        +  |   | < Back         Edit  |   | Cancel New Spot Save |
|                      |   | [ Search...        ] |   | [   hero photo     ] |   | PHOTO                |
|   (☕)      (🌳)      |   | [img] Blue Bottle    |   | Ritual Coffee        |   |  [ Add Photo ]       |
|        (●) you       |   |       Cafe  ★★★★☆    |   | ☕ Cafe              |   | DETAILS              |
|  (🔭)                |   | [img] Bernal Hill    |   | ★★★★★                |   |  Title  [        ]   |
|            (✨)      |   |       Viewpoint ★★★★★ |   | 🏢 Valencia, Mission |   |  Category  Cafe >    |
|                      |   | [img] Dolores Park   |   | Notes text...        |   |  Rating   ★★★☆☆      |
|              [◎]     |   |       Park  ★★★★☆    |   | [  small map     ]   |   | LOCATION             |
|----------------------|   |----------------------|   | [ Get Directions ]   |   |  Use Current Loc.    |
|  Map   |   Spots     |   |  Map   |   Spots     |   |                      |   |  [ Search place  ]   |
+----------------------+   +----------------------+   +----------------------+   | NOTES  [         ]   |
                                                                                 +----------------------+
```

## Work Estimates (solo)

| Feature | Owner | Hours |
|---|---|---|
| SwiftData model + app setup | Pum | 2 |
| Map view with category pins + location | Pum | 3 |
| Add / Edit form (photo, GPS, search) | Pum | 5 |
| List with search, filter, sort, delete | Pum | 3 |
| Detail screen + Apple Maps directions | Pum | 2 |
| Testing and polish | Pum | 2 |
| **Total** | | **17** |

## Project Structure

```
NeighborhoodSpotJournal/
  NeighborhoodSpotJournalApp.swift   App entry, SwiftData container, tab bar
  Spot.swift                         @Model + SpotCategory (colors, icons)
  LocationManager.swift              CLLocationManager wrapper
  SpotMapView.swift                  Map home screen
  SpotListView.swift                 List, row, thumbnail, star rating views
  SpotDetailView.swift               Detail + directions
  SpotFormView.swift                 Add / edit form, photo, GPS, search
```

## Setup

1. Xcode: File > New > Project > iOS App. Name it `NeighborhoodSpotJournal`, Interface SwiftUI, Storage None.
2. Delete the generated `ContentView.swift` and `NeighborhoodSpotJournalApp.swift`, then drag in the files from this folder.
3. Target > Info > add `Privacy - Location When In Use Usage Description` with a short reason, e.g. "Used to save spots at your current location."
4. Target > General > Display Name: `Spotbook`.
5. Set the deployment target to iOS 17.0 or later and run.

In the Simulator, set a location with Features > Location > Custom Location (or Apple).

## Attribution

All code written for this class. Uses only Apple frameworks, no third-party dependencies.
