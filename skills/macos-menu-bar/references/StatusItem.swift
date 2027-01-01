import AppKit
import SwiftUI

/// Screen coordinates. Use this same target when filtering outside clicks.
struct StatusButtonTarget {
    let button: NSRect
    let screen: NSRect
    let barHeight: CGFloat

    func contains(_ point: NSPoint) -> Bool {
        // Ignore the temporary frame at the screen origin during installation.
        guard button.intersects(screen), button.maxY >= screen.maxY - barHeight else { return false }
        // Include the top edge but leave the next item's first pixel alone.
        return point.x >= button.minX && point.x < button.maxX &&
            point.y >= button.minY && point.y <= screen.maxY
    }
}

/// Retain one instance in the app delegate or an app-scoped controller.
/// The owner supplies the presentation and dismisses it before removal.
@MainActor
final class StatusItem: NSObject {
    private var item: NSStatusItem?
    private var edgeMonitor: Any?
    private struct Display: Equatable {
        let value: String?
        let scale: CGFloat
    }
    private var lastDisplay: Display?
    private let toggle: (NSStatusBarButton) -> Void
    var secondaryClick: ((NSStatusBarButton) -> Void)?

    var hitArea: StatusButtonTarget? {
        guard let button = item?.button, let window = button.window, let screen = window.screen else { return nil }
        return StatusButtonTarget(
            button: window.convertToScreen(button.convert(button.bounds, to: nil)),
            screen: screen.frame,
            barHeight: max(NSStatusBar.system.thickness, screen.safeAreaInsets.top)
        )
    }

    init(toggle: @escaping (NSStatusBarButton) -> Void) {
        self.toggle = toggle
    }

    func install() {
        guard item == nil else { return }
        let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item = status
        status.button?.target = self
        status.button?.action = #selector(clicked(_:))
        status.button?.sendAction(on: [.leftMouseDown, .rightMouseUp])
        status.button?.setAccessibilityLabel("Memory")
        // AppKit can deliver a press above the button to its window only.
        edgeMonitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            guard let self, let button = self.item?.button, let window = button.window,
                  event.window === window, event.modifierFlags.isDisjoint(with: [.command, .control]),
                  let target = self.hitArea else { return event }
            let point = window.convertPoint(toScreen: event.locationInWindow)
            guard point.y >= target.button.maxY, target.contains(point) else { return event }
            self.toggle(button)
            return nil // Consume only the press we handled.
        }
        update(freePercent: nil, availableWidth: 0)
    }

    @objc private func clicked(_ button: NSStatusBarButton) {
        if let event = NSApp.currentEvent, event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            secondaryClick?(button)
        } else {
            toggle(button)
        }
    }

    /// Pass a width budget in points for the current display. Zero means icon only.
    func update(freePercent: Int?, availableWidth: CGFloat) {
        guard let button = item?.button else { return }
        let value = freePercent.map { "\($0)%" } ?? "–"
        let spoken = freePercent.map { "\($0) percent free or cached" } ?? "Reading unavailable"
        button.toolTip = spoken
        button.setAccessibilityValue(spoken)

        // Reserve three digits so the item stays still when 9% becomes 10%.
        let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
        let digits = ceil(("100%" as NSString).size(withAttributes: [.font: font]).width)
        let display = Display(value: availableWidth >= 18 + 4 + digits ? value : nil,
                              scale: button.window?.backingScaleFactor ?? 2)
        guard display != lastDisplay else { return }

        var image: NSImage?
        if let text = display.value {
            let strip = HStack(spacing: 4) {
                Image(systemName: "memorychip").frame(width: 18)
                Text(text).frame(width: digits, alignment: .trailing)
            }
            .font(Font(font))
            .foregroundStyle(.black)
            .frame(height: 20)
            .fixedSize()
            let renderer = ImageRenderer(content: strip)
            renderer.scale = display.scale
            image = renderer.nsImage
        }
        if image == nil {
            image = NSImage(systemSymbolName: "memorychip", accessibilityDescription: nil)
        }
        image?.isTemplate = true
        button.image = image
        lastDisplay = display
    }

    func remove() {
        guard let item else { return }
        if let edgeMonitor { NSEvent.removeMonitor(edgeMonitor) }
        edgeMonitor = nil
        NSStatusBar.system.removeStatusItem(item)
        self.item = nil
        lastDisplay = nil
    }
}
