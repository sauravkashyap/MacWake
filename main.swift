import Cocoa

if CommandLine.arguments.contains("--test-assertions") {
    let manager = PowerAssertionManager()
    manager.start(reason: "MacWake: test assertions")
    print(
        """
        systemAssertionID=\(manager.systemAssertionID) displayAssertionID=\(manager.displayAssertionID)
        lastSystemCreateResult=\(manager.lastSystemCreateResult) lastDisplayCreateResult=\(manager.lastDisplayCreateResult)
        """
    )
    manager.stop()
    print("stopped")
    exit(0)
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()

