//
//  ReservationApiModel+Domain.swift
//  Landmarks
//
//  Mapping from API model to domain model with validation.
//

import Foundation

extension ReservationApiModel {
    func domainModel(landmarks: [Landmark]) -> Reservation? {
        guard let landmarkId = landmarkId,
              let landmarkUUID = UUID(uuidString: landmarkId),
              let landmark = landmarks.first(where: { $0.id == landmarkUUID }),
              let dateString = date,
              let parsedDate = ISO8601DateFormatter().date(from: dateString),
              let partySize = partySize,
              partySize > 0,
              let statusString = status,
              let status = Reservation.Status(rawValue: statusString),
              let reservationId = UUID(uuidString: id) else {
            return nil
        }

        return Reservation(
            id: reservationId,
            landmark: landmark,
            date: parsedDate,
            partySize: partySize,
            status: status
        )
    }
}
