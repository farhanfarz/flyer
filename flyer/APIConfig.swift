//
//  APIConfig.swift
//  flyer
//
//  Created by Assistant on 09/03/2026.
//

import Foundation

protocol APIConfig {
    var baseURL: URL { get }
    var session: URLSession { get }
}

struct DefaultAPIConfig: APIConfig {
    let baseURL: URL
    let session: URLSession

    init(baseURL: URL = URL(string: "http://localhost:11434/api/")!, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }
}
