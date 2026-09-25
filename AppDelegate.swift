import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let assertionManager = PowerAssertionManager()

    private var statusItem: NSStatusItem?
    private var keepAwakeMenuItem: NSMenuItem?

    private let inactiveSymbolName = "power.circle"
    private let activeSymbolName = "power.circle.fill"

    private let userDefaultsKey = "keepAwakeEnabled"

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let statusBar = NSStatusBar.system
        let item = statusBar.statusItem(withLength: NSStatusItem.variableLength)

        let button = item.button
        button?.title = ""
        button?.toolTip = "MacWake"

        statusItem = item

        let menu = NSMenu()

        let toggleItem = NSMenuItem(
            title: "Keep Awake",
            action: #selector(toggleKeepAwake(_:)),
            keyEquivalent: ""
        )
        let initiallyOn = UserDefaults.standard.bool(forKey: userDefaultsKey)
        toggleItem.state = initiallyOn ? .on : .off
        keepAwakeMenuItem = toggleItem
        menu.addItem(toggleItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp(_:)), keyEquivalent: "q")
        menu.addItem(quitItem)

        item.menu = menu

        updateStatusIcon(isActive: initiallyOn)

        if initiallyOn {
            assertionManager.start(reason: "MacWake: keep awake")
        }
    }

    @objc private func toggleKeepAwake(_ sender: NSMenuItem) {
        let turningOn = sender.state != .on
        sender.state = turningOn ? .on : .off
        UserDefaults.standard.set(turningOn, forKey: userDefaultsKey)

        if turningOn {
            assertionManager.start(reason: "MacWake: keep awake")
        } else {
            assertionManager.stop()
        }

        updateStatusIcon(isActive: turningOn)
    }

    private func updateStatusIcon(isActive: Bool) {
        guard let button = statusItem?.button else { return }
        let symbolName = isActive ? activeSymbolName : inactiveSymbolName
        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil) {
            image.isTemplate = true
            button.image = image
        } else {
            button.image = nil
        }
    }

    @objc private func quitApp(_ sender: Any?) {
        NSApp.terminate(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        assertionManager.stop()
    }
}

