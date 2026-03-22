#!/usr/bin/swift
// RecoverWindows.swift
// Moves all windows from all monitors back to the main screen.
// Requires macOS Accessibility permissions (System Settings > Privacy & Security > Accessibility).

import Cocoa

func recoverWindows() {
    let mainScreen = NSScreen.main!
    let mainFrame = mainScreen.visibleFrame

    // Target area: top-left of the main screen with cascading offset
    let startX = mainFrame.origin.x + 40
    let startY = mainFrame.origin.y + 40
    let cascadeOffset: CGFloat = 30

    guard let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
        print("Fehler: Fensterliste konnte nicht abgerufen werden.")
        return
    }

    // Get list of running applications for AX access
    let runningApps = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }

    var movedCount = 0
    var appWindows: [(pid: pid_t, appName: String, axWindow: AXUIElement)] = []

    for app in runningApps {
        let axApp = AXUIElementCreateApplication(app.processIdentifier)
        var windowsRef: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &windowsRef)

        guard result == .success, let windows = windowsRef as? [AXUIElement] else {
            continue
        }

        for window in windows {
            let appName = app.localizedName ?? "Unbekannt"
            appWindows.append((pid: app.processIdentifier, appName: appName, axWindow: window))
        }
    }

    print("Gefundene Fenster: \(appWindows.count)")
    print("Hauptbildschirm: \(Int(mainFrame.size.width))x\(Int(mainFrame.size.height))")
    print("---")

    for (index, entry) in appWindows.enumerated() {
        let window = entry.axWindow

        // Read current position
        var posRef: CFTypeRef?
        var sizeRef: CFTypeRef?
        AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &posRef)
        AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeRef)

        var currentPos = CGPoint.zero
        var currentSize = CGSize.zero

        if let posRef = posRef {
            AXValueGetValue(posRef as! AXValue, .cgPoint, &currentPos)
        }
        if let sizeRef = sizeRef {
            AXValueGetValue(sizeRef as! AXValue, .cgSize, &currentSize)
        }

        // Check if window is on the main screen
        let windowRect = CGRect(origin: currentPos, size: currentSize)
        let mainScreenBounds = CGRect(
            x: mainFrame.origin.x,
            y: 0,  // CGWindow coordinates start at top-left
            width: mainFrame.size.width,
            height: mainFrame.size.height + (mainScreen.frame.height - mainFrame.height)
        )

        let isOnMainScreen = mainScreenBounds.contains(currentPos) ||
            mainScreenBounds.intersects(windowRect)

        // Calculate new position (cascade windows)
        let newX = startX + CGFloat(index) * cascadeOffset
        let newY = startY + CGFloat(index) * cascadeOffset

        // Ensure window fits on screen
        var newWidth = min(currentSize.width, mainFrame.size.width - 80)
        var newHeight = min(currentSize.height, mainFrame.size.height - 80)

        // Only resize if the window is too large
        if newWidth < currentSize.width || newHeight < currentSize.height {
            var size = CGSize(width: newWidth, height: newHeight)
            if let sizeValue = AXValueCreate(.cgSize, &size) {
                AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeValue)
            }
        }

        // Move window to main screen
        // Convert from Cocoa coordinates (bottom-left origin) to CG coordinates (top-left origin)
        let screenHeight = mainScreen.frame.height
        let menuBarHeight = screenHeight - mainFrame.size.height - mainFrame.origin.y
        var position = CGPoint(x: newX, y: menuBarHeight + CGFloat(index) * cascadeOffset + 10)

        if let posValue = AXValueCreate(.cgPoint, &position) {
            let moveResult = AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, posValue)
            if moveResult == .success {
                movedCount += 1
                let status = isOnMainScreen ? "repositioniert" : "zurueckgeholt"
                print("[\(status)] \(entry.appName): \(Int(currentSize.width))x\(Int(currentSize.height)) -> (\(Int(position.x)), \(Int(position.y)))")
            } else {
                print("[uebersprungen] \(entry.appName): Fenster konnte nicht bewegt werden (Fehler: \(moveResult.rawValue))")
            }
        }
    }

    print("---")
    print("\(movedCount) von \(appWindows.count) Fenstern auf den Hauptbildschirm verschoben.")
}

// Check accessibility permissions
let trusted = AXIsProcessTrustedWithOptions(
    [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
)

if !trusted {
    print("Bitte erteile die Bedienungshilfen-Berechtigung in:")
    print("Systemeinstellungen > Datenschutz & Sicherheit > Bedienungshilfen")
    print("")
    print("Fuege 'Terminal' (oder deine Terminal-App) zur Liste hinzu und starte das Programm erneut.")
    exit(1)
}

recoverWindows()
