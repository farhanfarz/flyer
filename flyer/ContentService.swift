//
//  ContentService.swift
//  flyer
//
//  Created by Farhan on 08/03/2026.
//

import Foundation
import Combine

struct StaticText: Codable, Identifiable, Equatable {
    // Assuming the API returns an id and text fields. Adjust if your API differs.
    let id: UUID
    let text: String
}

extension StaticText {
    static let mocks: [StaticText] = [
        StaticText(id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!, text: "Welcome to Flyer"),
        StaticText(id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!, text: "Your journey starts here."),
        StaticText(id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!, text: "Explore destinations and deals today."),
        StaticText(id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!, text: "Save your favorites and plan ahead."),
        StaticText(id: UUID(uuidString: "55555555-5555-5555-5555-555555555555")!, text: "Check in and manage trips easily.")
    ]
}

@MainActor
final class ContentService: ObservableObject {
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var staticTexts: [StaticText] = []

    private let config: NetworkClient

    init(config: NetworkClient) {
        self.config = config
    }

    @MainActor
    convenience init() {
        let config: NetworkClient = ServiceLocator.shared.resolve(NetworkClient.self)
        self.init(config: config)
    }

    func fetchStaticText() async {
        let fallback: [StaticText] = StaticText.mocks

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let decoded: [StaticText] = try await config.request(AppEndpoint.staticText)
            if decoded.isEmpty {
                self.errorMessage = "Received empty static content. Showing sample data."
                self.staticTexts = fallback
            } else {
                self.staticTexts = decoded
            }
        } catch {
            self.errorMessage = (error as NSError).localizedDescription
            self.staticTexts = []
        }
    }
}

