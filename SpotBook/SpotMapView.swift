import SwiftUI
import SwiftData
import MapKit

/*
Home screen. Shows every saved spot as a color-coded pin on top of the user's
location. Tapping a pin opens its detail screen, and the plus button opens
the add form as a sheet.
*/
struct SpotMapView: View {
    @Environment(LocationManager.self) private var locationManager
    @Query private var spots: [Spot]
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var selectedSpot: Spot?
    @State private var isShowingAddSpot = false

    var body: some View {
        NavigationStack {
            Map(position: $cameraPosition) {
                UserAnnotation()

                ForEach(spots) { spot in
                    Annotation(spot.title, coordinate: spot.coordinate) {
                        Button {
                            selectedSpot = spot
                        } label: {
                            Image(systemName: spot.category.systemImageName)
                                .font(.callout)
                                .foregroundStyle(.white)
                                .padding(8)
                                .background(spot.category.color, in: Circle())
                                .overlay(Circle().stroke(.white, lineWidth: 2))
                        }
                    }
                }
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .navigationTitle("My Spots")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button {
                    isShowingAddSpot = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $isShowingAddSpot) {
                SpotFormView(spotToEdit: nil)
            }
            .navigationDestination(item: $selectedSpot) { spot in
                SpotDetailView(spot: spot)
            }
            .onAppear {
                locationManager.requestLocation()
            }
        }
    }
}
