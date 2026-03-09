import Foundation
import Combine

@MainActor
final class BrandService: ObservableObject {
    @Published private(set) var brands: [Brand] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let config: NetworkClient

    init(config: NetworkClient) {
        self.config = config
    }

    @MainActor
    convenience init() {
        let config: NetworkClient = ServiceLocator.shared.resolve(NetworkClient.self)
        self.init(config: config)
    }

    func fetchBrands() async {
        let fallback: [Brand] = Brand.mocks
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let decoded: [Brand] = try await config.request(AppEndpoint.brands)
            if decoded.isEmpty {
                self.errorMessage = "Received empty brand list. Showing sample data."
                self.brands = fallback
            } else {
                self.brands = decoded
            }
        } catch {
            self.errorMessage = (error as NSError).localizedDescription
            self.brands = fallback
        }
    }
}
