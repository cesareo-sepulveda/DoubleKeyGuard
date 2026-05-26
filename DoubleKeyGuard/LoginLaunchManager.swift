import Foundation
import ServiceManagement

@MainActor
final class LoginLaunchManager: ObservableObject {
    @Published private(set) var isEnabled = false
    @Published private(set) var statusMessage = "Launch at login is off."

    init() {
        refreshStatus()
    }

    func refreshStatus() {
        guard #available(macOS 13.0, *) else {
            isEnabled = false
            statusMessage = "Launch at login requires macOS 13 or newer."
            return
        }

        switch SMAppService.mainApp.status {
        case .enabled:
            isEnabled = true
            statusMessage = "Launch at login is enabled."
        case .requiresApproval:
            isEnabled = false
            statusMessage = "Launch at login needs approval in System Settings -> Login Items."
        case .notRegistered:
            isEnabled = false
            statusMessage = "Launch at login is off."
        case .notFound:
            isEnabled = false
            statusMessage = "Launch at login could not be configured."
        @unknown default:
            isEnabled = false
            statusMessage = "Launch at login status is unknown."
        }
    }

    func setEnabled(_ enabled: Bool) {
        guard #available(macOS 13.0, *) else {
            statusMessage = "Launch at login requires macOS 13 or newer."
            return
        }

        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            refreshStatus()
        } catch {
            refreshStatus()
            statusMessage = errorMessage(for: error, enabling: enabled)
        }
    }

    private func errorMessage(for error: Error, enabling: Bool) -> String {
        let action = enabling ? "enable" : "disable"
        let nsError = error as NSError
        let message = nsError.localizedDescription.lowercased()

        if message.contains("signature") {
            return "Could not \(action) launch at login. The app must be code signed."
        }

        return "Could not \(action) launch at login: \(nsError.localizedDescription)"
    }
}
