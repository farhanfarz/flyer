import Foundation
import Combine

@MainActor
final class SessionManager: ObservableObject {
    enum State {
        case unauthenticated
        case authenticated(token: String)
        case guest
    }

    @Published private(set) var state: State = .unauthenticated

    var isAuthenticated: Bool {
        if case .authenticated = state { return true }
        return false
    }

    func setAuthenticated(token: String) {
        state = .authenticated(token: token)
    }

    func continueAsGuest() {
        state = .guest
    }

    func signOut() {
        state = .unauthenticated
    }
}
