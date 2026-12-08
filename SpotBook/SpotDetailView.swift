import SwiftUI
import MapKit

/*
Full view of one spot: hero photo, rating, neighborhood/address, notes,
a small map preview, and a button that hands off to Apple Maps for
walking directions. Edit opens the same form used for adding.
*/
struct SpotDetailView: View {
    let spot: Spot
    @State private var isShowingEdit = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                heroPhoto

                VStack(alignment: .leading, spacing: 8) {
                    Label(spot.category.rawValue, systemImage: spot.category.systemImageName)
                        .font(.subheadline)
                        .foregroundStyle(spot.category.color)

                    RatingView(rating: .constant(spot.rating))
                        .allowsHitTesting(false)

                    if !spot.address.isEmpty {
                        Label(spot.address, systemImage: "building.2")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Text("Saved \(spot.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if !spot.notes.isEmpty {
                    Text(spot.notes)
                        .font(.body)
                }

                Map(initialPosition: .region(MKCoordinateRegion(center: spot.coordinate, latitudinalMeters: 600, longitudinalMeters: 600))) {
                    Marker(spot.title, systemImage: spot.category.systemImageName, coordinate: spot.coordinate)
                        .tint(spot.category.color)
                }
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .allowsHitTesting(false)

                Button {
                    openDirectionsInAppleMaps()
                } label: {
                    Label("Get Directions", systemImage: "figure.walk")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .navigationTitle(spot.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            Button("Edit") { isShowingEdit = true }
        }
        .sheet(isPresented: $isShowingEdit) {
            SpotFormView(spotToEdit: spot)
        }
    }

    @ViewBuilder
    private var heroPhoto: some View {
        if let photoData = spot.photoData, let image = UIImage(data: photoData) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(height: 240)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    /*
    Builds an MKMapItem from the saved coordinate and opens Apple Maps
    with walking directions from the user's current location.
    */
    private func openDirectionsInAppleMaps() {
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: spot.coordinate))
        mapItem.name = spot.title
        mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking])
    }
}
