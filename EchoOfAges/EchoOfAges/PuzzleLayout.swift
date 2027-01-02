// PuzzleLayout.swift
// EchoOfAges
//
// How big each puzzle board can be drawn on a screen of a given width.
// Kept apart from the views so the sums can be tested for every device: a board that
// is even a little too wide makes its whole screen wider than the device and cuts off
// the right-hand side. When a margin or spacing changes in a view, change it here too.

import Foundation

enum PuzzleLayout {

    // MARK: Egypt and Norse

    /// Padding around the cells, inside the board's border.
    static let gridPadding: CGFloat = 10

    static func gridCell(columns: Int, rows: Int, spacing: CGFloat,
                         availableWidth: CGFloat, availableHeight: CGFloat, maxCell: CGFloat) -> CGFloat {
        let byWidth  = (availableWidth  - CGFloat(columns - 1) * spacing - 2 * gridPadding) / CGFloat(columns)
        let byHeight = (availableHeight - CGFloat(rows - 1)    * spacing - 2 * gridPadding) / CGFloat(rows)
        return min(byWidth, byHeight, maxCell)
    }

    static func gridWidth(cell: CGFloat, columns: Int, spacing: CGFloat) -> CGFloat {
        CGFloat(columns) * cell + CGFloat(columns - 1) * spacing + 2 * gridPadding
    }

    // MARK: Maya

    /// Screen margin (18) plus the card's own padding (14), on both sides.
    static let mayaMargins: CGFloat = 64

    /// Levels 1–3 in portrait, where the wheel shares the height with the controls.
    static func mayaWheel(width: CGFloat, height: CGFloat, isPhone: Bool) -> CGFloat {
        let byHeight = max(height - (isPhone ? 380 : 540), 280)
        return min(width - mayaMargins, byHeight, 640)
    }

    /// Levels 4–5 in portrait.
    static func mayaTurningWheel(width: CGFloat) -> CGFloat {
        min(width - mayaMargins, 640)
    }

    // MARK: Celtic

    static let celticSpacing: CGFloat = 3
    /// Margin outside the card, both sides together. The landscape column needs none.
    static let celticMargins: CGFloat = 32

    /// Text and controls grow with the screen, from a 390 pt iPhone up to double size.
    static func celticScale(width: CGFloat) -> CGFloat {
        min(2, max(1, width / 390))
    }

    /// Everything in the card that isn't a cell: padding, gaps and the row-sum column.
    private static func celticExtras(columns: Int, scale: CGFloat) -> CGFloat {
        20 + CGFloat(columns) * celticSpacing + 38 * scale
    }

    static func celticCell(width: CGFloat, columns: Int, margins: CGFloat) -> CGFloat {
        let extras = celticExtras(columns: columns, scale: celticScale(width: width))
        return min(160, ((width - margins - extras) / CGFloat(columns)).rounded(.down))
    }

    static func celticCardWidth(cell: CGFloat, columns: Int, scale: CGFloat) -> CGFloat {
        CGFloat(columns) * cell + celticExtras(columns: columns, scale: scale)
    }

    // MARK: Chinese

    /// The wooden frame around the tray, both sides together.
    static let chineseFrame: CGFloat = 16
    /// Screen margin, both sides together.
    static let chineseMargins: CGFloat = 36

    static func chineseCell(width: CGFloat, columns: Int) -> CGFloat {
        max(44, min(width - chineseMargins - chineseFrame, 560) / CGFloat(columns))
    }
}
