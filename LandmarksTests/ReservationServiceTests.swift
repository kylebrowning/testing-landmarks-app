import XCTest
@testable import Landmarks

final class ReservationServiceTests: XCTestCase {

    @MainActor
    func testCreateReservation() async throws {
        let store = ReservationStore()
        let service = ReservationService.mock(store: store)

        let reservation = try await service.createReservation(
            Landmark.sampleData[0],
            Date(),
            4
        )

        XCTAssertEqual(reservation.landmark.id, Landmark.sampleData[0].id)
        XCTAssertEqual(reservation.partySize, 4)
        XCTAssertEqual(reservation.status, .confirmed)
        XCTAssertEqual(store.reservations.count, 1)
    }

    @MainActor
    func testCreateMultipleReservations() async throws {
        let store = ReservationStore()
        let service = ReservationService.mock(store: store)

        let first = try await service.createReservation(
            Landmark.sampleData[0], Date(), 2
        )
        let second = try await service.createReservation(
            Landmark.sampleData[1], Date(), 6
        )

        XCTAssertEqual(store.reservations.count, 2)
        XCTAssertNotEqual(first.id, second.id)
        XCTAssertEqual(first.landmark.id, Landmark.sampleData[0].id)
        XCTAssertEqual(second.landmark.id, Landmark.sampleData[1].id)
    }

    @MainActor
    func testCancelReservation() async throws {
        let store = ReservationStore()
        let service = ReservationService.mock(store: store)

        let reservation = try await service.createReservation(
            Landmark.sampleData[0], Date(), 4
        )
        XCTAssertEqual(store.reservations.count, 1)

        try await service.cancelReservation(reservation.id)
        XCTAssertEqual(store.reservations.count, 0)
    }

    @MainActor
    func testReserveAndVerifyFlow() async throws {
        let store = ReservationStore()
        let service = ReservationService.mock(store: store)

        // Create three reservations
        let r1 = try await service.createReservation(
            Landmark.sampleData[0], Date(), 2
        )
        let r2 = try await service.createReservation(
            Landmark.sampleData[1], Date(), 4
        )
        let r3 = try await service.createReservation(
            Landmark.sampleData[2], Date(), 1
        )

        XCTAssertEqual(store.reservations.count, 3)
        XCTAssertEqual(store.activeReservations.count, 3)

        // Cancel the middle one
        try await service.cancelReservation(r2.id)

        XCTAssertEqual(store.reservations.count, 2)
        XCTAssertTrue(store.reservations.contains { $0.id == r1.id })
        XCTAssertFalse(store.reservations.contains { $0.id == r2.id })
        XCTAssertTrue(store.reservations.contains { $0.id == r3.id })
    }

    @MainActor
    func testFetchReservations() async throws {
        let store = ReservationStore()
        let service = ReservationService.mock(store: store)

        _ = try await service.createReservation(
            Landmark.sampleData[0], Date(), 2
        )
        _ = try await service.createReservation(
            Landmark.sampleData[1], Date(), 3
        )

        let freshStore = ReservationStore()
        let freshService = ReservationService.mock(store: freshStore)

        try await freshService.fetchReservations()

        XCTAssertNotNil(freshStore.loadingState.value)
    }

    @MainActor
    func testCancelNonexistentReservation() async throws {
        let store = ReservationStore()
        let service = ReservationService.mock(store: store)

        try await service.cancelReservation(UUID())

        XCTAssertEqual(store.reservations.count, 0)
    }

    @MainActor
    func testCreateReservationForSameLandmarkTwice() async throws {
        let store = ReservationStore()
        let service = ReservationService.mock(store: store)

        let landmark = Landmark.sampleData[0]
        let first = try await service.createReservation(landmark, Date(), 2)
        let second = try await service.createReservation(landmark, Date(), 4)

        XCTAssertEqual(store.reservations.count, 2)
        XCTAssertNotEqual(first.id, second.id)
        XCTAssertEqual(first.landmark.id, second.landmark.id)
    }

    @MainActor
    func testServiceCallOrder() async throws {
        let store = ReservationStore()
        var callLog: [String] = []

        let service = ReservationService(
            store: store,
            createReservation: { landmark, date, partySize in
                callLog.append("create:\(landmark.name)")
                let reservation = Reservation(
                    id: UUID(),
                    landmark: landmark,
                    date: date,
                    partySize: partySize,
                    status: .confirmed
                )
                store.addReservation(reservation)
                return reservation
            },
            fetchReservations: {
                callLog.append("fetch")
                store.setReservations(store.reservations)
            },
            cancelReservation: { id in
                callLog.append("cancel:\(id)")
                store.removeReservation(id: id)
            }
        )

        let r = try await service.createReservation(
            Landmark.sampleData[0], Date(), 2
        )
        try await service.fetchReservations()
        try await service.cancelReservation(r.id)

        XCTAssertEqual(callLog.count, 3)
        XCTAssertTrue(callLog[0].hasPrefix("create:"))
        XCTAssertEqual(callLog[1], "fetch")
        XCTAssertTrue(callLog[2].hasPrefix("cancel:"))
    }

    @MainActor
    func testServiceErrorHandling() async throws {
        let store = ReservationStore()

        let service = ReservationService(
            store: store,
            createReservation: { _, _, _ in
                throw ReservationError.invalidResponse
            },
            fetchReservations: {
                store.setError(ReservationError.notFound)
            },
            cancelReservation: { _ in
                throw ReservationError.notFound
            }
        )

        do {
            _ = try await service.createReservation(
                Landmark.sampleData[0], Date(), 2
            )
            XCTFail("Expected error")
        } catch {
            XCTAssertTrue(error is ReservationError)
        }

        try await service.fetchReservations()
        if case .failed = store.loadingState {
            // Expected
        } else {
            XCTFail("Expected failed loading state")
        }

        do {
            try await service.cancelReservation(UUID())
            XCTFail("Expected error")
        } catch {
            XCTAssertTrue(error is ReservationError)
        }
    }
}
