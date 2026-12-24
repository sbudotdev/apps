import AppKit

// The spike's own test window: the only window the spike ever moves.
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let window = NSWindow(
    contentRect: NSRect(x: 200, y: 300, width: 480, height: 320),
    styleMask: [.titled, .resizable, .closable], backing: .buffered, defer: false)
window.title = "Sbu Snap spike window"
window.orderFrontRegardless()
print(ProcessInfo.processInfo.processIdentifier)
fflush(stdout)
app.run()
