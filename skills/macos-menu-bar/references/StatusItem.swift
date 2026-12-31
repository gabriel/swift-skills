import AppKit
import SwiftUI

/// Retain one instance in the app delegate or an app-scoped controller.
/// The owner supplies the presentation and dismisses it before removal.
@MainActor
final class StatusItem: NSObject {
    private var item: NSStatusItem?
    private struct Display: Equatable {
        let value: String?
        let scale: CGFloat
    }
    private var lastDisplay: Display?
    private let toggle: (NSStatusBarButton) -> Void

    init(toggle: @escaping (NSStatusBarButton) -> Void) {
        self.toggle = toggle
    }

    func install() {
        guard item == nil else { return }
        let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item = status
        status.button?.target = self
        status.button?.action = #selector(clicked(_:))
        status.button?.setAccessibilityLabel("Memory")
        update(freePercent: nil, availableWidth: 0)
    }

    @objc private func clicked(_ button: NSStatusBarButton) {
        toggle(button)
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
        NSStatusBar.system.removeStatusItem(item)
        self.item = nil
        lastDisplay = nil
    }
}
