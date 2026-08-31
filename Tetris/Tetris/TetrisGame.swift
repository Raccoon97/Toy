import SwiftUI
import Combine

// MARK: - Constants

let kBoardCols = 10
let kBoardRows = 20

// MARK: - Game Model

@MainActor
final class TetrisGame: ObservableObject {

    // Board: nil = empty, non-nil = locked colour
    @Published var board: [[TetrominoType?]] = TetrisGame.emptyBoard()
    @Published var current: Piece = Piece.spawn()
    @Published var next: Piece = Piece.spawn()
    @Published var ghost: Piece = Piece.spawn()
    @Published var score: Int = 0
    @Published var level: Int = 1
    @Published var linesCleared: Int = 0
    @Published var state: GameState = .playing

    enum GameState { case playing, paused, gameOver }

    private var timer: AnyCancellable?
    private let haptic = UIImpactFeedbackGenerator(style: .light)
    private let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)

    init() {
        updateGhost()
        startTimer()
    }

    // MARK: Public controls

    func moveLeft()  { tryMove(current.moved(dc: -1)) }
    func moveRight() { tryMove(current.moved(dc:  1)) }
    func softDrop()  { if !tryMove(current.moved(dr: 1)) { lock() } }

    func hardDrop() {
        current = ghost
        heavyHaptic.impactOccurred()
        lock()
    }

    func rotate() {
        let r = current.rotated()
        // Wall-kick offsets: 0, +1, -1, +2, -2
        for dc in [0, 1, -1, 2, -2] {
            if isValid(r.moved(dc: dc)) {
                current = r.moved(dc: dc)
                updateGhost()
                haptic.impactOccurred()
                return
            }
        }
    }

    func togglePause() {
        switch state {
        case .playing:
            state = .paused
            timer?.cancel()
        case .paused:
            state = .playing
            startTimer()
        case .gameOver:
            break
        }
    }

    func restart() {
        board = TetrisGame.emptyBoard()
        score = 0; level = 1; linesCleared = 0
        state = .playing
        current = Piece.spawn()
        next    = Piece.spawn()
        updateGhost()
        startTimer()
    }

    // MARK: Private helpers

    @discardableResult
    private func tryMove(_ p: Piece) -> Bool {
        guard isValid(p) else { return false }
        current = p
        updateGhost()
        return true
    }

    private func updateGhost() {
        var g = current
        while isValid(g.moved(dr: 1)) { g = g.moved(dr: 1) }
        ghost = g
    }

    private func isValid(_ p: Piece) -> Bool {
        for r in 0..<4 {
            for c in 0..<4 {
                guard p.cells[r][c] else { continue }
                let br = p.row + r, bc = p.col + c
                if bc < 0 || bc >= kBoardCols || br >= kBoardRows { return false }
                if br >= 0 && board[br][bc] != nil { return false }
            }
        }
        return true
    }

    private func lock() {
        // Stamp piece onto board
        for r in 0..<4 {
            for c in 0..<4 {
                guard current.cells[r][c] else { continue }
                let br = current.row + r, bc = current.col + c
                if br >= 0 && br < kBoardRows && bc >= 0 && bc < kBoardCols {
                    board[br][bc] = current.type
                }
            }
        }
        clearLines()
        spawnNext()
    }

    private func clearLines() {
        let fullRows = board.indices.filter { board[$0].allSatisfy { $0 != nil } }
        guard !fullRows.isEmpty else { return }
        let count = fullRows.count
        board = board.filter { !$0.allSatisfy { $0 != nil } }
        while board.count < kBoardRows {
            board.insert(Array(repeating: nil, count: kBoardCols), at: 0)
        }
        let pts = [0, 100, 300, 500, 800]
        score += pts[min(count, 4)] * level
        linesCleared += count
        level = linesCleared / 10 + 1
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        startTimer()   // refresh speed
    }

    private func spawnNext() {
        current = Piece(type: next.type, rotation: 0, col: 3, row: 0)
        next    = Piece.spawn()
        updateGhost()
        if !isValid(current) {
            state = .gameOver
            timer?.cancel()
            heavyHaptic.impactOccurred()
        }
    }

    private var dropInterval: TimeInterval { max(0.08, 1.0 - Double(level - 1) * 0.09) }

    private func startTimer() {
        timer?.cancel()
        timer = Timer.publish(every: dropInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, self.state == .playing else { return }
                self.softDrop()
            }
    }

    static func emptyBoard() -> [[TetrominoType?]] {
        Array(repeating: Array(repeating: nil, count: kBoardCols), count: kBoardRows)
    }
}
