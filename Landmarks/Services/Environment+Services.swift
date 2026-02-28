//
//  Environment+Services.swift
//  Landmarks
//
//  SwiftUI environment integration for services.
//  Inject services at the app level, access them anywhere.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var landmarkService: LandmarkService = .unimplemented
    @Entry var reservationService: ReservationService = .unimplemented
    @Entry var analyticsService: AnalyticsService = .unimplemented
}

// MARK: - View Extension for Convenience

extension View {
    func landmarkService(_ service: LandmarkService) -> some View {
        environment(\.landmarkService, service)
    }

    func reservationService(_ service: ReservationService) -> some View {
        environment(\.reservationService, service)
    }

    func analyticsService(_ service: AnalyticsService) -> some View {
        environment(\.analyticsService, service)
    }
}
