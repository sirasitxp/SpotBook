import SwiftUI
import SwiftData

/*
Sort options for the list screen.
*/
enum SpotSortOrder: String, CaseIterable, Identifiable {
    case newest = "Newest"
    case rating = "Rating"
    case name = "Name"

    var id: String { rawValue }
}

/*
Browsable list of all spots. Filtering by search text and category, and
sorting, all happen in memory on the queried array. For a personal journal
the data set is small, so this keeps the code simple.
*/
struct SpotListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var spots: [Spot]
    @State private var searchText = ""
    @State private var selectedCategory: SpotCategory?
    @State private var sortOrder: SpotSortOrder = .newest
    @State private var isShowingAddSpot = false

    private var filteredSpots: [Spot] {
        let matchingSpots = spots.filter { spot in
            let matchesCategory = selectedCategory == nil || spot.category == selectedCategory
            let matchesSearch = searchText.isEmpty
                || spot.title.localizedCaseInsensitiveContains(searchText)
                || spot.notes.localizedCaseInsensitiveContains(searchText)
                || spot.address.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }

        switch sortOrder {
        case .newest: return matchingSpots.sorted { $0.createdAt > $1.createdAt }
        case .rating: return matchingSpots.sorted { $0.rating > $1.rating }
        case .name: return matchingSpots.sorted { $0.title.localizedCompare($1.title) == .orderedAscending }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredSpots) { spot in
                    NavigationLink(value: spot) {
                        SpotRowView(spot: spot)
                    }
                }
                .onDelete(perform: deleteSpots)
            }
            .overlay {
                if filteredSpots.isEmpty {
                    ContentUnavailableView("No Spots", systemImage: "mappin.slash", description: Text("Tap + to save your first spot."))
                }
            }
            .navigationTitle("Spots")
            .searchable(text: $searchText, prompt: "Search title, notes, address")
            .navigationDestination(for: Spot.self) { spot in
                SpotDetailView(spot: spot)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Category", selection: $selectedCategory) {
                            Text("All").tag(SpotCategory?.none)
                            ForEach(SpotCategory.allCases) { category in
                                Label(category.rawValue, systemImage: category.systemImageName)
                                    .tag(SpotCategory?.some(category))
                            }
                        }
                        Picker("Sort", selection: $sortOrder) {
                            ForEach(SpotSortOrder.allCases) { order in
                                Text(order.rawValue).tag(order)
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddSpot = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSpot) {
                SpotFormView(spotToEdit: nil)
            }
        }
    }

    private func deleteSpots(at offsets: IndexSet) {
        let spotsToDelete = offsets.map { filteredSpots[$0] }
        for spot in spotsToDelete {
            modelContext.delete(spot)
        }
    }
}

/*
One row in the list: thumbnail (or category icon), title, category, stars.
*/
struct SpotRowView: View {
    let spot: Spot

    var body: some View {
        HStack(spacing: 12) {
            SpotThumbnailView(spot: spot, size: 56)

            VStack(alignment: .leading, spacing: 4) {
                Text(spot.title)
                    .font(.headline)
                Text(spot.category.rawValue)
                    .font(.caption)
                    .foregroundStyle(spot.category.color)
                RatingView(rating: .constant(spot.rating), starSize: 12)
                    .allowsHitTesting(false)
            }
        }
    }
}

/*
Square photo thumbnail. Falls back to the category icon when the spot has no photo.
*/
struct SpotThumbnailView: View {
    let spot: Spot
    let size: CGFloat

    var body: some View {
        Group {
            if let photoData = spot.photoData, let image = UIImage(data: photoData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: spot.category.systemImageName)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(spot.category.color)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

/*
Five tappable stars bound to an Int. Used as an input in the form and,
with a constant binding and hit testing off, as a read-only display elsewhere.
*/
struct RatingView: View {
    @Binding var rating: Int
    var starSize: CGFloat = 22

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { value in
                Image(systemName: value <= rating ? "star.fill" : "star")
                    .font(.system(size: starSize))
                    .foregroundStyle(.yellow)
                    .onTapGesture { rating = value }
            }
        }
    }
}
