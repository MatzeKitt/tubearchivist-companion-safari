//
//  AppDelegate.swift
//  macOS (App)
//
//  Created by Matthias Kittsteiner on 24.10.26.
//

import Cocoa
import Sparkle

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    /// Sparkle's updater. The feed and public key are set in Info.plist (`SUFeedURL`, `SUPublicEDKey`).
    private let updaterController = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)

    func applicationWillFinishLaunching(_ notification: Notification) {
        CrashReporter.start()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        addCheckForUpdatesMenuItem()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    /// Puts "Check for Updates…" below "About" in the app menu. The controller enables it
    /// only while no check or update is in progress.
    private func addCheckForUpdatesMenuItem() {
        guard let appMenu = NSApp.mainMenu?.items.first?.submenu else {
            return
        }

        let item = NSMenuItem(
            title: NSLocalizedString("Check for Updates…", comment: "App menu item"),
            action: #selector(SPUStandardUpdaterController.checkForUpdates(_:)),
            keyEquivalent: ""
        )
        item.target = updaterController
        appMenu.insertItem(item, at: min(1, appMenu.items.count))
    }

}
