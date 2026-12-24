import AppKit
import ApplicationServices

// Usage: SnapSpike perms | prompt | move <pid>
// `move` shifts the first window of <pid> by 40 pt, resizes it to 600x400, and reads the frame back.

func value<T>(_ element: AXUIElement, _ attribute: String, _ type: AXValueType, _ empty: T) -> (AXError, T) {
    var ref: CFTypeRef?
    let error = AXUIElementCopyAttributeValue(element, attribute as CFString, &ref)
    var out = empty
    if error == .success, let ref, CFGetTypeID(ref) == AXValueGetTypeID() {
        AXValueGetValue(ref as! AXValue, type, &out)
    }
    return (error, out)
}

let arguments = CommandLine.arguments.dropFirst()
let environment = ProcessInfo.processInfo.environment
print("sandbox container:", environment["APP_SANDBOX_CONTAINER_ID"] ?? "none (not sandboxed)")
print("home:", NSHomeDirectory())
print("AXIsProcessTrusted:", AXIsProcessTrusted())

switch arguments.first {
case "prompt":
    // Shows the system dialog and adds this binary to the Accessibility list.
    let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
    print("prompted, trusted:", AXIsProcessTrustedWithOptions(options))
case "move":
    guard let pid = arguments.dropFirst().first.flatMap({ pid_t($0) }) else { fatalError("move <pid>") }
    let app = AXUIElementCreateApplication(pid)
    var windowsRef: CFTypeRef?
    let listError = AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &windowsRef)
    print("read windows: AXError", listError.rawValue)
    guard let window = (windowsRef as? [AXUIElement])?.first else {
        print("RESULT: cannot read the other app's windows")
        exit(1)
    }
    let (_, before) = value(window, kAXPositionAttribute, .cgPoint, CGPoint.zero)
    var target = CGPoint(x: before.x + 40, y: before.y + 40)
    var size = CGSize(width: 600, height: 400)
    let setPosition = AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, AXValueCreate(.cgPoint, &target)!)
    let setSize = AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, AXValueCreate(.cgSize, &size)!)
    print("set position: AXError", setPosition.rawValue, " set size: AXError", setSize.rawValue)
    let (_, after) = value(window, kAXPositionAttribute, .cgPoint, CGPoint.zero)
    let (_, afterSize) = value(window, kAXSizeAttribute, .cgSize, CGSize.zero)
    print("before", before, "after", after, afterSize)
    let moved = after == target && afterSize == size
    print("RESULT:", moved ? "moved and resized" : "NOT moved")
    exit(moved ? 0 : 1)
default:
    break
}
