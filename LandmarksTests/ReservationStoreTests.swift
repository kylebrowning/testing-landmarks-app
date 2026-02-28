import XCTest
@testable import Landmarks

final class ReservationStoreTests: XCTestCase {

    @MainActor
    func testInitialState() async {
        let store = ReservationStore()

        XCTAssertTrue(store.reservations.isEmpty)
        XCTAssertTrue(store.activeReservations.isEmpty)
        XCTAssertTrue(store.pendingReservations.isEmpty)
        XCTAssertTrue(store.confirmedReservations.isEmpty)

        if case .idle = store.loadingState {
            // Expected
        } else {
            XCTFail("Expected idle loading state")
        }
    }

    @MainActor
    func testAddReservation() async {
        let store = ReservationStore()
        let reservation = Reservation.sample

        store.addReservation(reservation)

        XCTAssertEqual(store.reservations.count, 1)
        XCTAssertEqual(store.reservations.first?.id, reservation.id)
    }

    @MainActor
    func testAddMultipleReservations() async {
        let store = ReservationStore()

        for reservation in Reservation.sampleList {
            store.addReservation(reservation)
        }

        XCTAssertEqual(store.reservations.count, 3)
    }

    @MainActor
    func testRemoveReservation() async {
        let store = ReservationStore()
        let reservation = Reservation.sample

        store.addReservation(reservation)
        XCTAssertEqual(store.reservations.count, 1)

        store.removeReservation(id: reservation.id)
        XCTAssertTrue(store.reservations.isEmpty)
    }

    @MainActor
    func testRemoveNonexistentReservation() async {
        let store = ReservationStore()
        let reservation = Reservation.sample

        store.addReservation(reservation)
        store.removeReservation(id: UUID()) // different ID

        XCTAssertEqual(store.reservations.count, 1)
    }

    @MainActor
    func testActiveReservationsExcludesCancelled() async {
        let store = ReservationStore()

        let confirmed = Reservation(
            id: UUID(),
            landmark: Landmark.sampleData[0],
            date: Date(),
            partySize: 2,
            status: .confirmed
        )
        let cancelled = Reservation(
            id: UUID(),
            landmark: Landmark.sampleData[1],
            date: Date(),
            partySize: 4,
            status: .cancelled
        )
        let pending = Reservation(
            id: UUID(),
            landmark: Landmark.sampleData[2],
            date: Date(),
            partySize: 1,
            status: .pending
        )

        store.addReservation(confirmed)
        store.addReservation(cancelled)
        store.addReservation(pending)

        XCTAssertEqual(store.reservations.count, 3)
        XCTAssertEqual(store.activeReservations.count, 2)
        XCTAssertEqual(store.pendingReservations.count, 1)
        XCTAssertEqual(store.confirmedReservations.count, 1)
    }

    @MainActor
    func testSetReservationsReplacesAll() async {
        let store = ReservationStore()

        store.addReservation(Reservation.sample)
        XCTAssertEqual(store.reservations.count, 1)

        store.setReservations(Reservation.sampleList)
        XCTAssertEqual(store.reservations.count, 3)
    }

    @MainActor
    func testSetLoadingUpdatesState() async {
        let store = ReservationStore()

        store.setLoading()

        if case .loading = store.loadingState {
            // Expected
        } else {
            XCTFail("Expected loading state")
        }
    }

    @MainActor
    func testSetErrorUpdatesState() async {
        let store = ReservationStore()
        let error = ReservationError.notFound

        store.setError(error)

        if case .failed = store.loadingState {
            // Expected
        } else {
            XCTFail("Expected failed loading state")
        }
    }
}
