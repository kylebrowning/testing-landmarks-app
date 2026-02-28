import XCTest
@testable import Landmarks

final class ReservationMappingTests: XCTestCase {

    let sampleLandmarks = Landmark.sampleData

    func testValidReservationMaps() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 4,
            status: "confirmed"
        )

        let reservation = apiModel.domainModel(landmarks: sampleLandmarks)

        XCTAssertNotNil(reservation)
        XCTAssertEqual(reservation?.landmark.id, sampleLandmarks[0].id)
        XCTAssertEqual(reservation?.partySize, 4)
        XCTAssertEqual(reservation?.status, .confirmed)
    }

    func testMissingLandmarkIdReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: nil,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 2,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testInvalidLandmarkIdReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: "not-a-uuid",
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 2,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testUnknownLandmarkReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: UUID().uuidString,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 2,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testMissingDateReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: nil,
            partySize: 4,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testInvalidDateReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: "not-a-date",
            partySize: 4,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testZeroPartySizeReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 0,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testNegativePartySizeReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: -3,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testMissingStatusReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 2,
            status: nil
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testInvalidStatusReturnsNil() {
        let apiModel = ReservationApiModel(
            id: UUID().uuidString,
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 2,
            status: "expired"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }

    func testAllValidStatusesMap() {
        for status in Reservation.Status.allCases {
            let apiModel = ReservationApiModel(
                id: UUID().uuidString,
                landmarkId: sampleLandmarks[0].id.uuidString,
                date: ISO8601DateFormatter().string(from: Date()),
                partySize: 1,
                status: status.rawValue
            )

            let reservation = apiModel.domainModel(landmarks: sampleLandmarks)
            XCTAssertNotNil(reservation, "Status \(status.rawValue) should map successfully")
            XCTAssertEqual(reservation?.status, status)
        }
    }

    func testInvalidReservationIdReturnsNil() {
        let apiModel = ReservationApiModel(
            id: "not-a-uuid",
            landmarkId: sampleLandmarks[0].id.uuidString,
            date: ISO8601DateFormatter().string(from: Date()),
            partySize: 2,
            status: "confirmed"
        )

        XCTAssertNil(apiModel.domainModel(landmarks: sampleLandmarks))
    }
}
