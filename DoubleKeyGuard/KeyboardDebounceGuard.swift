import Foundation
import CoreGraphics
import ApplicationServices
import AppKit

final class KeyboardDebounceGuard: ObservableObject {
    private enum DefaultsKeys {
        static let enabled = "enabled"
        static let thresholdMs = "thresholdMs"
    }

    @Published var enabled: Bool {
        didSet {
            UserDefaults.standard.set(enabled, forKey: DefaultsKeys.enabled)
            if enabled && eventTap == nil {
                requestAccessibilityAndStart()
                return
            }
            updateStatus()
        }
    }

    @Published var thresholdMs: Double {
        didSet {
            UserDefaults.standard.set(thresholdMs, forKey: DefaultsKeys.thresholdMs)
            updateStatus()
        }
    }

    @Published private(set) var status: String = "Starting..."

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var lastKeyDownTime: [String: Double] = [:]

    var isFilteringActive: Bool {
        eventTap != nil && enabled
    }

    init() {
        let defaults = UserDefaults.standard

        if defaults.object(forKey: DefaultsKeys.enabled) == nil {
            defaults.set(true, forKey: DefaultsKeys.enabled)
        }

        if defaults.object(forKey: DefaultsKeys.thresholdMs) == nil {
            defaults.set(65.0, forKey: DefaultsKeys.thresholdMs)
        }

        self.enabled = defaults.bool(forKey: DefaultsKeys.enabled)
        self.thresholdMs = defaults.double(forKey: DefaultsKeys.thresholdMs)
        updateStatus()
    }

    func requestAccessibilityAndStart() {
        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
        ] as CFDictionary

        guard AXIsProcessTrustedWithOptions(options) else {
            status = "Accessibility permission is required."
            return
        }

        start()
    }

    func start() {
        guard eventTap == nil else {
            updateStatus()
            return
        }

        let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
        let userInfo = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: keyboardEventCallback,
            userInfo: userInfo
        ) else {
            status = "Could not create keyboard filter. Check Accessibility/Input Monitoring permissions."
            return
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)

        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }

        CGEvent.tapEnable(tap: tap, enable: true)
        updateStatus()
    }

    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }

        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        }

        runLoopSource = nil
        eventTap = nil
        lastKeyDownTime.removeAll()
        status = "Stopped."
    }

    func restart() {
        stop()
        requestAccessibilityAndStart()
    }

    func openPrivacySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }

        NSWorkspace.shared.open(url)
    }

    fileprivate func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        guard enabled, type == .keyDown else {
            return Unmanaged.passUnretained(event)
        }

        let isAutoRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        if isAutoRepeat {
            return Unmanaged.passUnretained(event)
        }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let usefulFlags = event.flags.intersection([
            .maskShift,
            .maskControl,
            .maskAlternate,
            .maskCommand,
            .maskNumericPad
        ])

        let keySignature = "\(keyCode)-\(usefulFlags.rawValue)"
        let nowMs = ProcessInfo.processInfo.systemUptime * 1000.0

        if let lastMs = lastKeyDownTime[keySignature] {
            let delta = nowMs - lastMs

            if delta >= 0 && delta < thresholdMs {
                return nil
            }
        }

        lastKeyDownTime[keySignature] = nowMs

        if lastKeyDownTime.count > 300 {
            lastKeyDownTime.removeAll()
            lastKeyDownTime[keySignature] = nowMs
        }

        return Unmanaged.passUnretained(event)
    }

    private func updateStatus() {
        if eventTap == nil {
            status = enabled
                ? "Idle. Grant Accessibility permission to activate filtering."
                : "Disabled."
            return
        }

        status = enabled
            ? "Active. Threshold: \(Int(thresholdMs)) ms."
            : "Paused. Threshold: \(Int(thresholdMs)) ms."
    }
}

private let keyboardEventCallback: CGEventTapCallBack = { _, type, event, refcon in
    guard let refcon else {
        return Unmanaged.passUnretained(event)
    }

    let keyboardGuard = Unmanaged<KeyboardDebounceGuard>
        .fromOpaque(refcon)
        .takeUnretainedValue()

    return keyboardGuard.handle(type: type, event: event)
}
