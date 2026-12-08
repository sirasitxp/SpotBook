import SwiftUI
import SwiftData
import CoreLocation

/*
A saved place. Category is stored as a plain String so SwiftData stays simple,
and exposed as a SpotCategory through a computed property. The photo uses
external storage so large images don't bloat the database file.
*/
@Model
final class Spot {
    var title: String
    var notes: String
    var categoryName: String
    var rating: Int
    var latitude: Double
    var longitude: Double
    var address: String
    @Attribute(.externalStorage) var photoData: Data?
    var createdAt: Date

    init(
        title: String,
        notes: String,
        category: SpotCategory,
        rating: Int,
        latitude: Double,
        longitude: Double,
        address: String,
        photoData: Data?
    ) {
        self.title = title
        self.notes = notes
        self.categoryName = category.rawValue
        self.rating = rating
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.photoData = photoData
        self.createdAt = Date()
    }

    var category: SpotCategory {
        get { SpotCategory(rawValue: categoryName) ?? .other }
        set { categoryName = newValue.rawValue }
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

/*
Fixed set of categories. Each one owns its pin color and SF Symbol,
so the map, list, and detail screens all look consistent.
*/
enum SpotCategory: String, CaseIterable, Identifiable {
    case cafe = "Cafe"
    case food = "Food"
    case viewpoint = "Viewpoint"
    case park = "Park"
    case hiddenGem = "Hidden Gem"
    case other = "Other"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .cafe: return .brown
        case .food: return .orange
        case .viewpoint: return .blue
        case .park: return .green
        case .hiddenGem: return .purple
        case .other: return .gray
        }
    }

    var systemImageName: String {
        switch self {
        case .cafe: return "cup.and.saucer.fill"
        case .food: return "fork.knife"
        case .viewpoint: return "binoculars.fill"
        case .park: return "leaf.fill"
        case .hiddenGem: return "sparkles"
        case .other: return "mappin"
        }
    }
}
