//
//  ReservationStore.swift
//  Landmarks
//
//  Observable store that holds reservation state.
//  Views observe this directly - no view model needed.
//

import Foundation

@MainActor
@Observable
final class ReservationStore {
    private(set) var reservations: [Reservation] = []
    private(set) var loadingState: LoadingState<[Reservation]> = .idle

    var activeReservations: [Reservation] {
        reservations.filter { $0.status != .cancelled }
    }

    var pendingReservations: [Reservation] {
        reservations.filter { $0.status == .pending }
    }

    var confirmedReservations: [Reservation] {
        reservations.filter { $0.status == .confirmed }
    }

    func addReservation(_ reservation: Reservation) {
        reservations.append(reservation)
        loadingState = .loaded(reservations)
    }

    func removeReservation(id: UUID) {
        reservations.removeAll { $0.id == id }
        loadingState = .loaded(reservations)
    }

    func setReservations(_ reservations: [Reservation]) {
        self.reservations = reservations
        loadingState = .loaded(reservations)
    }

    func setLoading() {
        loadingState = .loading
    }

    func setError(_ error: Error) {
        loadingState = .failed(error)
    }
}
