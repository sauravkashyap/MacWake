import Foundation
import IOKit.pwr_mgt

/// Creates/releases IOKit power assertions to prevent sleep.
final class PowerAssertionManager {
    private(set) var systemAssertionID: IOPMAssertionID = 0
    private(set) var displayAssertionID: IOPMAssertionID = 0
    private(set) var lastSystemCreateResult: IOReturn = 0
    private(set) var lastDisplayCreateResult: IOReturn = 0

    private var isActive: Bool {
        systemAssertionID != 0 || displayAssertionID != 0
    }

    func start(reason: String) {
        // Avoid duplicating assertions if the toggle is clicked multiple times.
        if isActive { return }

        // Prevent sleep triggered by user inactivity (system stays awake; display may still sleep).
        var sysID: IOPMAssertionID = 0
        let sysResult = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason as CFString,
            &sysID
        )
        lastSystemCreateResult = sysResult
        if sysResult == kIOReturnSuccess {
            systemAssertionID = sysID
        }

        // Prevent the display from turning off due to idle user activity.
        var dispID: IOPMAssertionID = 0
        let dispResult = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason as CFString,
            &dispID
        )
        lastDisplayCreateResult = dispResult
        if dispResult == kIOReturnSuccess {
            displayAssertionID = dispID
        }
    }

    func stop() {
        if systemAssertionID != 0 {
            _ = IOPMAssertionRelease(systemAssertionID)
            systemAssertionID = 0
        }

        if displayAssertionID != 0 {
            _ = IOPMAssertionRelease(displayAssertionID)
            displayAssertionID = 0
        }
    }
}

