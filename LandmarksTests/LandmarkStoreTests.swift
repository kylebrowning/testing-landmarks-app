import XCTest
@testable import Landmarks

final class LandmarkStoreTests: XCTestCase {

    @MainActor
    func testInitialState() async {
        let store = LandmarkStore()

        XCTAssertTrue(store.landmarks.isEmpty)
        XCTAssertTrue(store.featuredLandmarks.isEmpty)
        XCTAssertNil(store.selectedLandmark)
        XCTAssertNil(store.dataSource)

        if case .idle = store.loadingState {
            // Expected
        } else {
            XCTFail("Expected idle loading state")
        }
    }

    @MainActor
    func testSetLandmarks() async {
        let store = LandmarkStore()
        let landmarks = Landmark.sampleData

        store.setLandmarks(landmarks, source: .network)

        XCTAssertEqual(store.landmarks.count, landmarks.count)
        XCTAssertEqual(store.dataSource, .network)
        XCTAssertNotNil(store.lastUpdated)
    }

    @MainActor
    func testFeaturedLandmarks() async {
        let store = LandmarkStore()
        let landmarks = Landmark.sampleData

        store.setLandmarks(landmarks, source: .cache)

        let featured = store.featuredLandmarks
        XCTAssertTrue(featured.allSatisfy { $0.isFeatured })
    }

    @MainActor
    func testLandmarksByCategory() async {
        let store = LandmarkStore()
        let landmarks = Landmark.sampleData

        store.setLandmarks(landmarks, source: .network)

        let bridges = store.landmarks(for: .bridges)
        XCTAssertTrue(bridges.allSatisfy { $0.category == .bridges })
    }

    @MainActor
    func testSetLoading() async {
        let store = LandmarkStore()

        store.setLoading()

        XCTAssertTrue(store.loadingState.isLoading)
    }

    @MainActor
    func testSetError() async {
        let store = LandmarkStore()

        store.setError(URLError(.notConnectedToInternet))

        XCTAssertNotNil(store.loadingState.error)
    }

    @MainActor
    func testIsShowingCachedData() async {
        let store = LandmarkStore()

        store.setLandmarks(Landmark.sampleData, source: .cache)
        XCTAssertTrue(store.isShowingCachedData)

        store.setLandmarks(Landmark.sampleData, source: .network)
        XCTAssertFalse(store.isShowingCachedData)
    }

    @MainActor
    func testSetSelectedLandmark() async {
        let store = LandmarkStore()
        let landmark = Landmark.sampleData[0]

        store.setSelectedLandmark(landmark)
        XCTAssertEqual(store.selectedLandmark?.id, landmark.id)

        store.setSelectedLandmark(nil)
        XCTAssertNil(store.selectedLandmark)
    }
}
