import SwiftUI

// MARK: - Tetromino Type

enum TetrominoType: Int, CaseIterable {
    case I, O, T, S, Z, J, L

    var color: Color {
        switch self {
        case .I: return Color(red: 0.0, green: 0.85, blue: 1.0)
        case .O: return Color(red: 1.0, green: 0.85, blue: 0.0)
        case .T: return Color(red: 0.7, green: 0.2, blue: 1.0)
        case .S: return Color(red: 0.2, green: 0.9, blue: 0.4)
        case .Z: return Color(red: 1.0, green: 0.25, blue: 0.25)
        case .J: return Color(red: 0.2, green: 0.45, blue: 1.0)
        case .L: return Color(red: 1.0, green: 0.55, blue: 0.0)
        }
    }

    var glowColor: Color { color.opacity(0.6) }

    // 4×4 rotation states — each state is [row][col]
    var rotations: [[[Bool]]] {
        switch self {
        case .I:
            return [
                [[false, false, false, false],
                 [true,  true,  true,  true ],
                 [false, false, false, false],
                 [false, false, false, false]],

                [[false, false, true,  false],
                 [false, false, true,  false],
                 [false, false, true,  false],
                 [false, false, true,  false]],

                [[false, false, false, false],
                 [false, false, false, false],
                 [true,  true,  true,  true ],
                 [false, false, false, false]],

                [[false, true,  false, false],
                 [false, true,  false, false],
                 [false, true,  false, false],
                 [false, true,  false, false]]
            ]
        case .O:
            return [
                [[false, true,  true,  false],
                 [false, true,  true,  false],
                 [false, false, false, false],
                 [false, false, false, false]]
            ]
        case .T:
            return [
                [[false, true,  false, false],
                 [true,  true,  true,  false],
                 [false, false, false, false],
                 [false, false, false, false]],

                [[false, true,  false, false],
                 [false, true,  true,  false],
                 [false, true,  false, false],
                 [false, false, false, false]],

                [[false, false, false, false],
                 [true,  true,  true,  false],
                 [false, true,  false, false],
                 [false, false, false, false]],

                [[false, true,  false, false],
                 [true,  true,  false, false],
                 [false, true,  false, false],
                 [false, false, false, false]]
            ]
        case .S:
            return [
                [[false, true,  true,  false],
                 [true,  true,  false, false],
                 [false, false, false, false],
                 [false, false, false, false]],

                [[false, true,  false, false],
                 [false, true,  true,  false],
                 [false, false, true,  false],
                 [false, false, false, false]]
            ]
        case .Z:
            return [
                [[true,  true,  false, false],
                 [false, true,  true,  false],
                 [false, false, false, false],
                 [false, false, false, false]],

                [[false, false, true,  false],
                 [false, true,  true,  false],
                 [false, true,  false, false],
                 [false, false, false, false]]
            ]
        case .J:
            return [
                [[true,  false, false, false],
                 [true,  true,  true,  false],
                 [false, false, false, false],
                 [false, false, false, false]],

                [[false, true,  true,  false],
                 [false, true,  false, false],
                 [false, true,  false, false],
                 [false, false, false, false]],

                [[false, false, false, false],
                 [true,  true,  true,  false],
                 [false, false, true,  false],
                 [false, false, false, false]],

                [[false, true,  false, false],
                 [false, true,  false, false],
                 [true,  true,  false, false],
                 [false, false, false, false]]
            ]
        case .L:
            return [
                [[false, false, true,  false],
                 [true,  true,  true,  false],
                 [false, false, false, false],
                 [false, false, false, false]],

                [[false, true,  false, false],
                 [false, true,  false, false],
                 [false, true,  true,  false],
                 [false, false, false, false]],

                [[false, false, false, false],
                 [true,  true,  true,  false],
                 [true,  false, false, false],
                 [false, false, false, false]],

                [[true,  true,  false, false],
                 [false, true,  false, false],
                 [false, true,  false, false],
                 [false, false, false, false]]
            ]
        }
    }

    func cells(rotation: Int) -> [[Bool]] {
        rotations[rotation % rotations.count]
    }
}

// MARK: - Piece

struct Piece {
    var type: TetrominoType
    var rotation: Int = 0
    var col: Int          // left-edge column on board
    var row: Int          // top-edge row on board

    var cells: [[Bool]] { type.cells(rotation: rotation) }

    static func spawn() -> Piece {
        Piece(type: TetrominoType.allCases.randomElement()!, rotation: 0, col: 3, row: 0)
    }

    func rotated() -> Piece {
        var p = self; p.rotation = (rotation + 1) % type.rotations.count; return p
    }
    func moved(dc: Int = 0, dr: Int = 0) -> Piece {
        var p = self; p.col += dc; p.row += dr; return p
    }
}
