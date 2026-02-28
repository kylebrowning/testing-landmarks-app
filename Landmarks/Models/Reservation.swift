//
//  Reservation.swift
//  Landmarks
//
//  Domain model representing a validated, ready-to-use reservation.
//

import Foundation

struct Reservation: DomainModel, Identifiable, Cacheable {
    let id: UUID
    let landmark: Landmark
    let date: Date
    let partySize: Int
    let status: Status

    enum Status: String, Codable, CaseIterable {
        case pending
        case confirmed
        case cancelled
    }

    var cacheId: String { id.uuidString }
    static var cacheIdentifier: String { "reservations" }
}

// MARK: - Sample Data

extension Reservation {
    static var sample: Reservation {
        Reservation(
            id: UUID(),
            landmark: Landmark.sampleData[0],
            date: Date().addingTimeInterval(86400 * 7),
            partySize: 4,
            status: .confirmed
        )
    }

    static var sampleList: [Reservation] {
        [
            Reservation(
                id: UUID(),
                landmark: Landmark.sampleData[0],
                date: Date().addingTimeInterval(86400 * 7),
                partySize: 2,
                status: .confirmed
            ),
            Reservation(
                id: UUID(),
                landmark: Landmark.sampleData[1],
                date: Date().addingTimeInterval(86400 * 14),
                partySize: 6,
                status: .pending
            ),
            Reservation(
                id: UUID(),
                landmark: Landmark.sampleData[2],
                date: Date().addingTimeInterval(86400 * 3),
                partySize: 1,
                status: .cancelled
            ),
        ]
    }
}
