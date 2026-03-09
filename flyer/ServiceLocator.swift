//
//  ServiceLocator.swift
//  flyer
//
//  Created by Assistant on 09/03/2026.
//

import Foundation

final class ServiceLocator {
    static let shared = ServiceLocator()
    private init() { }
    private let lock = NSLock()

    private var services: [ObjectIdentifier: Any] = [:]

    func register<T>(_ type: T.Type, _ service: T) {
        let key = ObjectIdentifier(type)
        lock.lock(); defer { lock.unlock() }
        services[key] = service
    }

    func resolve<T>(_ type: T.Type = T.self) -> T {
        let key = ObjectIdentifier(type)
        lock.lock(); defer { lock.unlock() }
        guard let service = services[key] as? T else {
            fatalError("No registered service for type \(type)")
        }
        return service
    }
}

extension ServiceLocator {
    private static var didBootstrap = false

    static func bootstrap() {
        guard !didBootstrap else { return }
        didBootstrap = true

        let config = DefaultAPIConfig()
        let networkClient = URLSessionNetworkClient(baseURL: config.baseURL, session: config.session)
        let sessionManager = SessionManager()
        ServiceLocator.shared.register(APIConfig.self, config)
        ServiceLocator.shared.register(NetworkClient.self, networkClient)
        ServiceLocator.shared.register(SessionManager.self, sessionManager)
    }
}
