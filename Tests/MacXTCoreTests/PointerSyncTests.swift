import AppKit
import EmulatorDisplay
import GuestScreen
import MetalKit
import Testing
@testable import MacXTCore

@Test @MainActor func delayedPointerPictureDoesNotStartAnotherCornerReset() async throws {
    let device = try #require(MTLCreateSystemDefaultDevice())
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300), styleMask: .borderless, backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    let view = GuestView(frame: window.contentView!.bounds, device: device)
    view.isPaused = true
    window.contentView = view
    view.screen = ScreenSize(width: 400, height: 300)
    view.hasGuestPicture = true
    defer { view.releaseInput(); window.contentView = nil }
    var position = (x: 80, y: 60), corners = 0
    func picture() -> GuestPicture {
        var bytes = [UInt8](repeating: 255, count: 400 * 300 * 4)
        for y in position.y..<min(300, position.y + 16) {
            for x in position.x..<min(400, position.x + 11) {
                for c in 0..<3 { bytes[(y * 400 + x) * 4 + c] = 0 }
            }
        }
        return GuestPicture(bytes: bytes, format: .rgbx, screen: ScreenSize(width: 400, height: 300), rowBytes: 1600)
    }
    var shown = picture()
    view.guestPicture = { shown }
    view.onInput = { input in
        switch input {
        case let .moveAlone(dx, dy):
            corners += 1
            position = (max(0, position.x + dx), max(0, position.y + dy))
        case let .move(dx, dy): position = (position.x + dx, position.y + dy)
        default: break
        }
    }
    func move(_ x: Int, _ y: Int) throws {
        view.mouseMoved(with: try #require(NSEvent.mouseEvent(with: .mouseMoved,
            location: NSPoint(x: Double(x) + 0.5, y: 299.5 - Double(y)), modifierFlags: [], timestamp: 0,
            windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 0, pressure: 0)))
    }
    try move(80, 60)
    shown = picture()
    corners = 0
    try move(260, 180)
    // A continuous guest draw can hold the old picture for one guest second.
    try await Task.sleep(for: .milliseconds(600))
    #expect(corners == 0)
    shown = picture()
    try await Task.sleep(for: .milliseconds(900))
    #expect(corners == 0)
    #expect(position == (260, 180))
}
