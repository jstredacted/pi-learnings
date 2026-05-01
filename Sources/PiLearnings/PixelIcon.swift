import AppKit
import SwiftUI

enum PixelIconKind: String {
    case terminal
    case zap
    case check
    case debug
    case skull
    case loader
    case robot
    case sparkle
}

enum PillTheme {
    static let mint = NSColor(calibratedRed: 0.53, green: 1.0, blue: 0.69, alpha: 1.0)
    static let darkMint = NSColor(calibratedRed: 0.35, green: 0.75, blue: 0.50, alpha: 1.0)
    static let idle = NSColor(calibratedWhite: 0.58, alpha: 1.0)
    static let error = NSColor(calibratedRed: 1.0, green: 0.42, blue: 0.42, alpha: 1.0)
    static let warning = NSColor(calibratedRed: 1.0, green: 0.84, blue: 0.24, alpha: 1.0)
    static let foreground = NSColor(calibratedWhite: 0.92, alpha: 1.0)
    static let foregroundDim = NSColor(calibratedWhite: 0.68, alpha: 1.0)
    static let pitchBlack = NSColor(calibratedWhite: 0.08, alpha: 1.0)
    static let background = NSColor(calibratedWhite: 0.08, alpha: 0.94)
    static let border = NSColor(calibratedWhite: 1.0, alpha: 0.08)
}

private enum PixelIconData {
    static let maps: [PixelIconKind: [String]] = [
        .terminal: [
            "11111111",
            "10000001",
            "10100001",
            "10010001",
            "10100001",
            "10000001",
            "11111111",
            "00000000",
        ],
        .zap: [
            "00111000",
            "00110000",
            "01100000",
            "11111100",
            "00111000",
            "00011100",
            "00001110",
            "00111100",
        ],
        .check: [
            "00000001",
            "00000011",
            "00000110",
            "10001100",
            "11011000",
            "01110000",
            "00100000",
            "00000000",
        ],
        .debug: [
            "00111100",
            "01011010",
            "11111111",
            "10111101",
            "11111111",
            "01011010",
            "00111100",
            "00011000",
        ],
        .skull: [
            "00111100",
            "01111110",
            "11111111",
            "11011011",
            "11111111",
            "01111110",
            "00100100",
            "01100110",
        ],
        .loader: [
            "00011000",
            "00111100",
            "01100110",
            "11000011",
            "11000011",
            "01100110",
            "00111100",
            "00011000",
        ],
        .robot: [
            "00111100",
            "01111110",
            "11011011",
            "11111111",
            "10111101",
            "11111111",
            "01011010",
            "10000001",
        ],
        .sparkle: [
            "00011000",
            "01011010",
            "00111100",
            "11111111",
            "00111100",
            "01011010",
            "00011000",
            "00000000",
        ],
    ]
}

@MainActor
final class PixelIconRenderer {
    static let shared = PixelIconRenderer()
    private var cache: [String: NSImage] = [:]

    func image(for kind: PixelIconKind, color: NSColor, pixelSize: CGFloat = 2) -> NSImage {
        let key = "\(kind.rawValue)-\(color.description)-\(pixelSize)"
        if let cached = cache[key] {
            return cached
        }

        let rows = PixelIconData.maps[kind] ?? PixelIconData.maps[.terminal]!
        let size = NSSize(width: CGFloat(rows[0].count) * pixelSize, height: CGFloat(rows.count) * pixelSize)
        let image = NSImage(size: size)
        image.lockFocus()
        NSColor.clear.setFill()
        NSBezierPath(rect: NSRect(origin: .zero, size: size)).fill()
        color.setFill()

        for (rowIndex, row) in rows.enumerated() {
            for (columnIndex, char) in row.enumerated() where char == "1" {
                let x = CGFloat(columnIndex) * pixelSize
                let y = CGFloat(rows.count - 1 - rowIndex) * pixelSize
                NSBezierPath(rect: NSRect(x: x, y: y, width: pixelSize, height: pixelSize)).fill()
            }
        }

        image.unlockFocus()
        image.isTemplate = false
        cache[key] = image
        return image
    }
}

struct PixelIconView: View {
    let kind: PixelIconKind
    let color: NSColor
    let pixelSize: CGFloat

    var body: some View {
        Image(nsImage: PixelIconRenderer.shared.image(for: kind, color: color, pixelSize: pixelSize))
            .interpolation(.none)
            .antialiased(false)
            .frame(
                width: PixelIconRenderer.shared.image(for: kind, color: color, pixelSize: pixelSize).size.width,
                height: PixelIconRenderer.shared.image(for: kind, color: color, pixelSize: pixelSize).size.height
            )
    }
}
