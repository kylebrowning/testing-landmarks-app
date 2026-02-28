//
//  ReservationApiModel.swift
//  Landmarks
//
//  API model representing what the server sends for reservations.
//

import Foundation

struct ReservationApiModel: ApiModel, Identifiable {
    let id: String
    let landmarkId: String?
    let date: String?
    let partySize: Int?
    let status: String?
}

struct CreateReservationRequest: Codable {
    let landmarkId: String
    let date: String
    let partySize: Int
}
