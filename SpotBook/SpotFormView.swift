import SwiftUI
import SwiftData
import MapKit
import PhotosUI

/*
One form for both adding and editing. When spotToEdit is nil a new Spot is
inserted on save; otherwise the existing one is updated in place. Fields live
in local @State and are only written to the model on Save, so Cancel discards
changes. Location comes from either the current GPS fix (reverse geocoded for
a neighborhood name) or an MKLocalSearch result.
*/
struct SpotFormView: View {
    let spotToEdit: Spot?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(LocationManager.self) private var locationManager

    @State private var title = ""
    @State private var notes = ""
    @State private var category: SpotCategory = .cafe
    @State private var rating = 3
    @State private var address = ""
    @State private var coordinate: CLLocationCoordinate2D?
    @State private var photoData: Data?
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var searchQuery = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var hasLoadedExistingSpot = false

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty && coordinate != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Photo") {
                    if let photoData, let image = UIImage(data: photoData) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 180)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label(photoData == nil ? "Add Photo" : "Change Photo", systemImage: "photo")
                    }
                }

                Section("Details") {
                    TextField("Title", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(SpotCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.systemImageName)
                                .tag(category)
                        }
                    }
                    HStack {
                        Text("Rating")
                        Spacer()
                        RatingView(rating: $rating)
                    }
                }

                Section("Location") {
                    if coordinate != nil {
                        Label(address.isEmpty ? "Location set" : address, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }

                    Button {
                        Task { await useCurrentLocation() }
                    } label: {
                        Label("Use Current Location", systemImage: "location.fill")
                    }

                    TextField("Search address or place", text: $searchQuery)
                        .submitLabel(.search)
                        .onSubmit { Task { await searchPlaces() } }

                    ForEach(searchResults, id: \.self) { mapItem in
                        Button {
                            selectSearchResult(mapItem)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(mapItem.name ?? "Unknown")
                                    .foregroundStyle(.primary)
                                Text(mapItem.placemark.title ?? "")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section("Notes") {
                    TextField("What makes this spot special?", text: $notes, axis: .vertical)
                        .lineLimit(3...8)
                }
            }
            .navigationTitle(spotToEdit == nil ? "New Spot" : "Edit Spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveSpot() }
                        .disabled(!canSave)
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task { await loadPhoto(from: newItem) }
            }
            .onAppear {
                loadExistingSpot()
                locationManager.requestLocation()
            }
        }
    }

    /*
    Copies the spot being edited into the form's local state, once.
    */
    private func loadExistingSpot() {
        guard let spot = spotToEdit, !hasLoadedExistingSpot else { return }
        title = spot.title
        notes = spot.notes
        category = spot.category
        rating = spot.rating
        address = spot.address
        coordinate = spot.coordinate
        photoData = spot.photoData
        hasLoadedExistingSpot = true
    }

    /*
    Loads the picked photo and re-encodes it as JPEG to keep storage small.
    */
    private func loadPhoto(from item: PhotosPickerItem?) async {
        guard let item, let data = try? await item.loadTransferable(type: Data.self) else { return }
        photoData = UIImage(data: data)?.jpegData(compressionQuality: 0.7) ?? data
    }

    /*
    Uses the latest GPS fix and reverse geocodes it so the spot gets a
    readable "name, neighborhood, city" summary instead of raw coordinates.
    */
    private func useCurrentLocation() async {
        guard let currentLocation = locationManager.currentLocation else {
            locationManager.requestLocation()
            return
        }
        coordinate = currentLocation
        let location = CLLocation(latitude: currentLocation.latitude, longitude: currentLocation.longitude)
        if let placemark = try? await CLGeocoder().reverseGeocodeLocation(location).first {
            address = [placemark.name, placemark.subLocality, placemark.locality]
                .compactMap { $0 }
                .joined(separator: ", ")
        }
    }

    /*
    Runs an MKLocalSearch for the typed query, biased toward the user's area.
    */
    private func searchPlaces() async {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchQuery
        if let currentLocation = locationManager.currentLocation {
            request.region = MKCoordinateRegion(center: currentLocation, latitudinalMeters: 10_000, longitudinalMeters: 10_000)
        }
        let response = try? await MKLocalSearch(request: request).start()
        searchResults = response?.mapItems ?? []
    }

    private func selectSearchResult(_ mapItem: MKMapItem) {
        coordinate = mapItem.placemark.coordinate
        address = mapItem.placemark.title ?? ""
        if title.isEmpty {
            title = mapItem.name ?? ""
        }
        searchResults = []
        searchQuery = ""
    }

    private func saveSpot() {
        guard let coordinate else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)

        if let spot = spotToEdit {
            spot.title = trimmedTitle
            spot.notes = notes
            spot.category = category
            spot.rating = rating
            spot.address = address
            spot.latitude = coordinate.latitude
            spot.longitude = coordinate.longitude
            spot.photoData = photoData
        } else {
            let newSpot = Spot(
                title: trimmedTitle,
                notes: notes,
                category: category,
                rating: rating,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                address: address,
                photoData: photoData
            )
            modelContext.insert(newSpot)
        }
        dismiss()
    }
}
