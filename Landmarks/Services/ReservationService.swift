//
//  ReservationService.swift
//  Landmarks
//
//  Closure-based service for reservation operations.
//

import Foundation

// MARK: - Reservation Service

struct ReservationService: Sendable {
    let store: ReservationStore
    var createReservation: @Sendable (Landmark, Date, Int) async throws -> Reservation
    var fetchReservations: @Sendable () async throws -> Void
    var cancelReservation: @Sendable (UUID) async throws -> Void
}

// MARK: - Errors

enum ReservationError: Error, LocalizedError {
    case invalidResponse
    case notFound

    var errorDescription: String? {
        switch self {
        case .invalidResponse: "The server returned an invalid reservation."
        case .notFound: "Reservation not found."
        }
    }
}

// MARK: - Live Implementation

extension ReservationService {
    static func live(
        client: NetworkClient,
        baseURL: URL
    ) -> ReservationService {
        let store = ReservationStore()

        return ReservationService(
            store: store,
            createReservation: { landmark, date, partySize in
                let url = baseURL.appendingPathComponent("reservations")
                let body = CreateReservationRequest(
                    landmarkId: landmark.id.uuidString,
                    date: ISO8601DateFormatter().string(from: date),
                    partySize: partySize
                )
                let apiModel = try await client.send(
                    ReservationApiModel.self,
                    to: url,
                    body: body
                )
                guard let reservation = apiModel.domainModel(landmarks: [landmark]) else {
                    throw ReservationError.invalidResponse
                }
                await store.addReservation(reservation)
                return reservation
            },
            fetchReservations: {
                await store.setLoading()
                let url = baseURL.appendingPathComponent("reservations")
                let apiModels = try await client.fetch(
                    [ReservationApiModel].self,
                    from: url
                )
                let reservations = apiModels.compactMap {
                    $0.domainModel(landmarks: Landmark.sampleData)
                }
                await store.setReservations(reservations)
            },
            cancelReservation: { id in
                let url = baseURL.appendingPathComponent("reservations/\(id)")
                _ = try await client.delete(url)
                await store.removeReservation(id: id)
            }
        )
    }
}

// MARK: - Mock Implementation

extension ReservationService {
    static func mock(store: ReservationStore? = nil) -> ReservationService {
        let store = store ?? ReservationStore()
        let mockStore = MockReservationStore()

        return ReservationService(
            store: store,
            createReservation: { landmark, date, partySize in
                try await Task.sleep(for: .milliseconds(100))
                let reservation = mockStore.createReservation(
                    landmark: landmark,
                    date: date,
                    partySize: partySize
                )
                await store.addReservation(reservation)
                return reservation
            },
            fetchReservations: {
                await store.setLoading()
                try await Task.sleep(for: .milliseconds(200))
                await store.setReservations(mockStore.reservations)
            },
            cancelReservation: { id in
                try await Task.sleep(for: .milliseconds(100))
                mockStore.cancel(id: id)
                await store.removeReservation(id: id)
            }
        )
    }
}

// MARK: - Preview Implementation

extension ReservationService {
    static var preview: ReservationService {
        let store = ReservationStore()

        Task { @MainActor in
            store.setReservations(Reservation.sampleList)
        }

        return ReservationService(
            store: store,
            createReservation: { landmark, date, partySize in
                let reservation = Reservation(
                    id: UUID(),
                    landmark: landmark,
                    date: date,
                    partySize: partySize,
                    status: .confirmed
                )
                await store.addReservation(reservation)
                return reservation
            },
            fetchReservations: { },
            cancelReservation: { id in
                await store.removeReservation(id: id)
            }
        )
    }
}

// MARK: - Unimplemented

extension ReservationService {
    static var unimplemented: ReservationService {
        ReservationService(
            store: ReservationStore(),
            createReservation: { _, _, _ in
                fatalError("createReservation not implemented")
            },
            fetchReservations: {
                fatalError("fetchReservations not implemented")
            },
            cancelReservation: { _ in
                fatalError("cancelReservation not implemented")
            }
        )
    }
}
