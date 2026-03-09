import Foundation
import Combine

@MainActor
class AuthLoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    private let session: SessionManager
    struct LoginResponse: Decodable { let token: String }
    
    private let config: NetworkClient

    init(config: NetworkClient, session: SessionManager) {
        self.config = config
        self.session = session
    }

    @MainActor
    convenience init() {
        let config: NetworkClient = ServiceLocator.shared.resolve(NetworkClient.self)
        let session: SessionManager = ServiceLocator.shared.resolve(SessionManager.self)
        self.init(config: config, session: session)
    }
    
    func login() async {
        errorMessage = nil
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your email and password."
            return
        }
        isLoading = true
        do {
            let response: LoginResponse = try await config.request(AppEndpoint.login(email: email, password: password))
            session.setAuthenticated(token: response.token)
        } catch {
            errorMessage = "Failed to login. Please try again."
        }
        isLoading = false
    }
    
    func continueAsGuest() {
        session.continueAsGuest()
    }
}

