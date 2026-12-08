# SpotBook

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

![Spotbook wireframes](Spotbook-wireframes.png)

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
SpotBook/
  SpotBookApp.swift                  App entry, SwiftData container, tab bar
  Spot.swift                         @Model + SpotCategory (colors, icons)
  LocationManager.swift              CLLocationManager wrapper
  SpotMapView.swift                  Map home screen
  SpotListView.swift                 List, row, thumbnail, star rating views
  SpotDetailView.swift               Detail + directions
  SpotFormView.swift                 Add / edit form, photo, GPS, search
```

## Setup

1. Open `SpotBook.xcodeproj` in Xcode 16 or later.
2. Pick an iPhone simulator and press Cmd+R.
3. In the Simulator, set a location with Features > Location > Apple (or Custom Location).

To run on a real iPhone, pick your team under Signing & Capabilities first.

## Attribution

All code written for this class. Uses only Apple frameworks, no third-party dependencies.
