import SwiftUI
import SwiftData

/*
App entry point. Creates one shared LocationManager and passes it down
through the environment, and sets up the SwiftData container for Spot.
*/
@main
struct SpotBookApp: App {
    @State private var locationManager = LocationManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(locationManager)
        }
        .modelContainer(for: Spot.self)
    }
}

/*
Root view with two tabs: the map (home) and the searchable list.
*/
struct ContentView: View {
    var body: some View {
        TabView {
            SpotMapView()
                .tabItem { Label("Map", systemImage: "map") }

            SpotListView()
                .tabItem { Label("Spots", systemImage: "list.bullet") }
        }
    }
}
