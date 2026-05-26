import SwiftUI
import AppKit

@main
struct DoubleKeyGuardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let keyboardGuard = KeyboardDebounceGuard()
    let loginLaunchManager = LoginLaunchManager()

    private var statusItem: NSStatusItem?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupMenuBarItem()
        keyboardGuard.requestAccessibilityAndStart()
        rebuildMenu()
    }

    func applicationWillTerminate(_ notification: Notification) {
        keyboardGuard.stop()
    }

    private func setupMenuBarItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = item.button {
            if let image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "DoubleKeyGuard") {
                image.isTemplate = true
                button.image = image
            } else {
                button.title = "DKG"
            }

            button.toolTip = "DoubleKeyGuard"
        }

        statusItem = item
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        let titleItem = NSMenuItem(title: "DoubleKeyGuard", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)

        let statusMenuItem = NSMenuItem(title: keyboardGuard.status, action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)

        let activeStatusTitle = keyboardGuard.isFilteringActive ? "Filter active" : "Filter not active"
        let activeStatusItem = NSMenuItem(title: activeStatusTitle, action: nil, keyEquivalent: "")
        activeStatusItem.isEnabled = false
        menu.addItem(activeStatusItem)

        menu.addItem(.separator())

        let toggleTitle = keyboardGuard.enabled ? "Disable Filter" : "Enable Filter"
        let toggleItem = NSMenuItem(title: toggleTitle, action: #selector(toggleFilter), keyEquivalent: "")
        toggleItem.target = self
        menu.addItem(toggleItem)

        let thresholdItem = NSMenuItem(title: "Threshold: \(Int(keyboardGuard.thresholdMs)) ms", action: nil, keyEquivalent: "")
        thresholdItem.isEnabled = false
        menu.addItem(thresholdItem)

        let launchAtLoginTitle = loginLaunchManager.isEnabled ? "Disable Launch at Login" : "Enable Launch at Login"
        let launchAtLoginItem = NSMenuItem(title: launchAtLoginTitle, action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        launchAtLoginItem.target = self
        menu.addItem(launchAtLoginItem)

        let decreaseItem = NSMenuItem(title: "Decrease Threshold -5 ms", action: #selector(decreaseThreshold), keyEquivalent: "")
        decreaseItem.target = self
        menu.addItem(decreaseItem)

        let increaseItem = NSMenuItem(title: "Increase Threshold +5 ms", action: #selector(increaseThreshold), keyEquivalent: "")
        increaseItem.target = self
        menu.addItem(increaseItem)

        menu.addItem(.separator())

        let openWindowItem = NSMenuItem(title: "Open Window", action: #selector(openSettingsWindow), keyEquivalent: "")
        openWindowItem.target = self
        menu.addItem(openWindowItem)

        let privacyItem = NSMenuItem(title: "Open Privacy Settings", action: #selector(openPrivacySettings), keyEquivalent: "")
        privacyItem.target = self
        menu.addItem(privacyItem)

        let restartItem = NSMenuItem(title: "Restart Filter", action: #selector(restartFilter), keyEquivalent: "")
        restartItem.target = self
        menu.addItem(restartItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem?.menu = menu
    }

    @objc private func toggleFilter() {
        keyboardGuard.enabled.toggle()
        rebuildMenu()
    }

    @objc private func increaseThreshold() {
        keyboardGuard.thresholdMs = min(300, keyboardGuard.thresholdMs + 5)
        rebuildMenu()
    }

    @objc private func decreaseThreshold() {
        keyboardGuard.thresholdMs = max(20, keyboardGuard.thresholdMs - 5)
        rebuildMenu()
    }

    @objc private func restartFilter() {
        keyboardGuard.restart()
        loginLaunchManager.refreshStatus()
        rebuildMenu()
    }

    @objc private func toggleLaunchAtLogin() {
        loginLaunchManager.setEnabled(!loginLaunchManager.isEnabled)
        rebuildMenu()
    }

    @objc private func openPrivacySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }

        NSWorkspace.shared.open(url)
    }

    @objc private func openSettingsWindow() {
        if settingsWindow == nil {
            let contentView = ContentView(keyboardGuard: keyboardGuard) {
                [weak self] in self?.rebuildMenu()
            }
            .environmentObject(loginLaunchManager)

            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 430, height: 280),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )

            window.title = "DoubleKeyGuard"
            window.center()
            window.contentView = NSHostingView(rootView: contentView)
            window.isReleasedWhenClosed = false

            settingsWindow = window
        }

        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
