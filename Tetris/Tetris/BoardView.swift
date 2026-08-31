import SwiftUI

// MARK: - Board View

struct BoardView: View {
    @ObservedObject var game: TetrisGame

    // Precomputed overlay: current + ghost overlaid on board
    private var displayGrid: [[(color: Color, isGhost: Bool)?]] {
        var grid: [[(color: Color, isGhost: Bool)?]] =
            Array(repeating: Array(repeating: nil, count: kBoardCols), count: kBoardRows)

        // Locked cells
        for r in 0..<kBoardRows {
            for c in 0..<kBoardCols {
                if let t = game.board[r][c] {
                    grid[r][c] = (t.color, false)
                }
            }
        }
        // Ghost
        for dr in 0..<4 {
            for dc in 0..<4 {
                guard game.ghost.cells[dr][dc] else { continue }
                let r = game.ghost.row + dr, c = game.ghost.col + dc
                guard r >= 0, r < kBoardRows, c >= 0, c < kBoardCols else { continue }
                if grid[r][c] == nil {
                    grid[r][c] = (game.ghost.type.color, true)
                }
            }
        }
        // Active piece
        for dr in 0..<4 {
            for dc in 0..<4 {
                guard game.current.cells[dr][dc] else { continue }
                let r = game.current.row + dr, c = game.current.col + dc
                guard r >= 0, r < kBoardRows, c >= 0, c < kBoardCols else { continue }
                grid[r][c] = (game.current.type.color, false)
            }
        }
        return grid
    }

    var body: some View {
        GeometryReader { geo in
            let cellSize = min(geo.size.width / CGFloat(kBoardCols),
                               geo.size.height / CGFloat(kBoardRows))
            let boardW = cellSize * CGFloat(kBoardCols)
            let boardH = cellSize * CGFloat(kBoardRows)

            ZStack {
                // Board background
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )

                // Grid lines
                Canvas { ctx, size in
                    let cs = min(size.width / CGFloat(kBoardCols),
                                 size.height / CGFloat(kBoardRows))
                    for col in 0...kBoardCols {
                        let x = CGFloat(col) * cs
                        var p = Path(); p.move(to: .init(x: x, y: 0)); p.addLine(to: .init(x: x, y: size.height))
                        ctx.stroke(p, with: .color(.white.opacity(0.05)), lineWidth: 0.5)
                    }
                    for row in 0...kBoardRows {
                        let y = CGFloat(row) * cs
                        var p = Path(); p.move(to: .init(x: 0, y: y)); p.addLine(to: .init(x: size.width, y: y))
                        ctx.stroke(p, with: .color(.white.opacity(0.05)), lineWidth: 0.5)
                    }
                }

                // Cells
                VStack(spacing: 0) {
                    ForEach(0..<kBoardRows, id: \.self) { r in
                        HStack(spacing: 0) {
                            ForEach(0..<kBoardCols, id: \.self) { c in
                                CellView(cell: displayGrid[r][c], size: cellSize)
                            }
                        }
                    }
                }
            }
            .frame(width: boardW, height: boardH)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

// MARK: - Cell View

struct CellView: View {
    let cell: (color: Color, isGhost: Bool)?
    let size: CGFloat

    var body: some View {
        ZStack {
            if let cell {
                if cell.isGhost {
                    RoundedRectangle(cornerRadius: 2)
                        .strokeBorder(cell.color.opacity(0.4), lineWidth: 1.5)
                        .frame(width: size - 2, height: size - 2)
                } else {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [cell.color, cell.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: size - 2, height: size - 2)
                        .shadow(color: cell.color.opacity(0.5), radius: 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.35), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .center
                                    )
                                )
                                .frame(width: size - 2, height: size - 2)
                        )
                }
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Mini Board (Next Piece)

struct MiniPieceView: View {
    let piece: Piece
    let cellSize: CGFloat

    var body: some View {
        // Bounding box 4×4 but trim empty rows/cols visually
        VStack(spacing: 0) {
            ForEach(0..<4, id: \.self) { r in
                HStack(spacing: 0) {
                    ForEach(0..<4, id: \.self) { c in
                        if piece.cells[r][c] {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(
                                    LinearGradient(
                                        colors: [piece.type.color, piece.type.color.opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: cellSize - 1, height: cellSize - 1)
                                .shadow(color: piece.type.color.opacity(0.5), radius: 3)
                        } else {
                            Color.clear
                                .frame(width: cellSize - 1, height: cellSize - 1)
                        }
                    }
                }
            }
        }
        .frame(width: cellSize * 4, height: cellSize * 4)
    }
}
