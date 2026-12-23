import AppKit
import CoreGraphics

/// A macOS privacy permission the app depends on, with its live state and a
/// way to reach the matching System Settings list. Apps cannot grant these
/// themselves; the user must flip the switch.
@MainActor
struct AppPermission {
    let name: String
    let purpose: String
    let isGranted: () -> Bool
    /// Registers the app in the System Settings list (and may show the system
    /// prompt), so there is a switch to enable when the list opens.
    let request: () -> Void
    let openSettings: () -> Void

    static let all = [
        AppPermission(name: "Screen Recording",
                      purpose: "Needed to capture text from the screen. Relaunch MacOCR after enabling it.",
                      isGranted: { CGPreflightScreenCaptureAccess() },
                      request: { _ = CGRequestScreenCaptureAccess() },
                      openSettings: { openPrivacyPane("Privacy_ScreenCapture") }),
        AppPermission(name: "Accessibility",
                      purpose: "Needed to type the clipboard with Option + Shift + 2 or Option + Shift + 1. Recent macOS versions call this list System & App Protection Override.",
                      isGranted: { CGPreflightPostEventAccess() },
                      request: { _ = CGRequestPostEventAccess() },
                      // Not Privacy_AccessibilityApps: on macOS 27 that list only
                      // holds assistive apps, while this one holds MacOCR.
                      openSettings: { openPrivacyPane("Privacy_Accessibility") })
    ]

    static func settingsURL(_ anchor: String) -> URL? {
        URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?\(anchor)")
    }

    private static func openPrivacyPane(_ anchor: String) {
        if let url = settingsURL(anchor) { NSWorkspace.shared.open(url) }
    }
}
