import AppKit
import os

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "appdelegate")

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            logger.info("open: \(url.absoluteString, privacy: .public)")
            Task { @MainActor in
                DevOpsRadioApp.handleURL(url)
            }
        }
    }
}
