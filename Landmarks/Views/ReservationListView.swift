//
//  ReservationListView.swift
//  Landmarks
//
//  Displays active reservations with swipe-to-cancel.
//

import SwiftUI

struct ReservationListView: View {
    @Environment(\.reservationService) private var reservationService

    var body: some View {
        let store = reservationService.store

        Group {
            if store.activeReservations.isEmpty {
                ContentUnavailableView(
                    "No Reservations",
                    systemImage: "calendar.badge.plus",
                    description: Text("Reserve a visit from any landmark detail page.")
                )
            } else {
                List {
                    ForEach(store.activeReservations) { reservation in
                        ReservationRow(reservation: reservation)
                            .swipeActions(edge: .trailing) {
                                Button("Cancel", role: .destructive) {
                                    Task {
                                        try? await reservationService.cancelReservation(reservation.id)
                                    }
                                }
                            }
                    }
                }
            }
        }
        .navigationTitle("Reservations")
        .task {
            try? await reservationService.fetchReservations()
        }
    }
}

struct ReservationRow: View {
    let reservation: Reservation

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(reservation.landmark.name)
                    .font(.headline)
                Text(reservation.date, style: .date)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 4) {
                Image(systemName: "person.2")
                Text("\(reservation.partySize)")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
