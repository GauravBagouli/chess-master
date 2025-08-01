//
//  ChessViewModel.swift
//  Chess Master
//
//  Created by Gaurav Bagouli on 01/08/25.
//

import SwiftUI

struct Move {
    let from: (Int, Int)
    let to: (Int, Int)
}

class ChessViewModel: ObservableObject {
    @Published var board: Board = initialBoardSetup()
    @Published var currentPlayerIsWhite = true
    @Published var selectedPosition: (Int, Int)? = nil
    @Published var legalMoves: [(Int, Int)] = []
    @Published var statusMessage: String? = nil
    @Published var gameOver = false


    func selectSquare(row: Int, col: Int) {
        if let selected = selectedPosition {
            if legalMoves.contains(where: { $0 == (row, col) }) {
                makeMove(from: selected, to: (row, col))
                selectedPosition = nil
                legalMoves = []
            } else {
                selectedPosition = nil
                legalMoves = []
            }
        } else if let piece = board[row][col], piece.isWhite == currentPlayerIsWhite {
            selectedPosition = (row, col)
            legalMoves = generateLegalMoves(fromRow: row, col: col)
        }
    }
    
    func updateCheckStatus() {
        if isInCheck(isWhite: true) {
            statusMessage = "White is in check!"
        } else if isInCheck(isWhite: false) {
            statusMessage = "Black is in check!"
        } else {
            statusMessage = nil
        }
    }
    
    func isInCheck(isWhite: Bool) -> Bool {
        guard let kingPosition = findKing(isWhite: isWhite) else { return false }

        for row in 0..<8 {
            for col in 0..<8 {
                if let piece = board[row][col], piece.isWhite != isWhite {
                    let moves = MoveValidator.legalMoves(for: piece, at: (row, col), on: board)
                    if moves.contains(where: { $0 == kingPosition }) {
                        return true
                    }
                }
            }
        }

        return false
    }

    func findKing(isWhite: Bool) -> (Int, Int)? {
        for row in 0..<8 {
            for col in 0..<8 {
                if let piece = board[row][col], piece.type == .king, piece.isWhite == isWhite {
                    return (row, col)
                }
            }
        }
        return nil
    }


    func makeMove(from: (Int, Int), to: (Int, Int)) {
        movePiece(fromRow: from.0, fromCol: from.1, toRow: to.0, toCol: to.1)
        
        currentPlayerIsWhite.toggle()
        
        updateCheckStatus()
        
        if !currentPlayerIsWhite {
            performAIMove()
        }
    }

    
    func isCheckmate(forWhite: Bool) -> Bool {
        if !isInCheck(isWhite: forWhite) {
            return false
        }

        for row in 0..<8 {
            for col in 0..<8 {
                guard let piece = board[row][col], piece.isWhite == forWhite else { continue }

                let legalMoves = generateLegalMoves(fromRow: row, col: col)
                if !legalMoves.isEmpty {
                    return false
                }
            }
        }

        return true
    }
    
    func generatePseudoMoves(fromRow row: Int, col: Int) -> [(Int, Int)] {
        guard let piece = board[row][col] else { return [] }
        return MoveValidator.legalMoves(for: piece, at: (row, col), on: board)
    }

    func generateLegalMoves(fromRow row: Int, col: Int) -> [(Int, Int)] {
        guard let piece = board[row][col] else { return [] }

        let pseudoMoves = generatePseudoMoves(fromRow: row, col: col)
        return pseudoMoves.filter { isMoveSafe(from: (row, col), to: $0) }
    }
    
    func isMoveSafe(from: (Int, Int), to: (Int, Int)) -> Bool {
        var tempBoard = board

        tempBoard[to.0][to.1] = tempBoard[from.0][from.1]
        tempBoard[from.0][from.1] = nil

        let isWhite = tempBoard[to.0][to.1]?.isWhite ?? true
        let clonedViewModel = ChessViewModel()
        clonedViewModel.board = tempBoard
        return !clonedViewModel.isInCheck(isWhite: isWhite)
    }

    func performAIMove() {
        guard !currentPlayerIsWhite else { return }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // 1. Generate all legal moves for black
            let allMoves = self.generateAllLegalMoves(isWhite: false)

            // 2. Filter only those that don't leave king in check
            let safeMoves = allMoves.filter { move in
                var simulatedBoard = self.board
                simulatedBoard[move.to.0][move.to.1] = simulatedBoard[move.from.0][move.from.1]
                simulatedBoard[move.from.0][move.from.1] = nil
                return !self.isInCheck(isWhite: false)
            }

            // 3. If no moves, check if in checkmate or stalemate
            if safeMoves.isEmpty {
                if self.isInCheck(isWhite: false) {
                    self.statusMessage = "Checkmate! White wins 🏆"
                } else {
                    self.statusMessage = "Stalemate 🤝"
                }
                self.gameOver = true
                return
            }

            // 4. Pick a random safe move
            let chosenMove = safeMoves.randomElement()!
            self.movePiece(fromRow: chosenMove.from.0, fromCol: chosenMove.from.1,
                           toRow: chosenMove.to.0, toCol: chosenMove.to.1)

            self.currentPlayerIsWhite.toggle()

            // 5. Check if white is now in check
            if self.isInCheck(isWhite: true) {
                self.statusMessage = "Check to White!"
            } else {
                self.statusMessage = nil
            }
        }
    }
    
    private func movePiece(fromRow: Int, fromCol: Int, toRow: Int, toCol: Int) {
        guard let piece = board[fromRow][fromCol] else { return }

        if let target = board[toRow][toCol], target.type == .king {
            // Prevent capturing the king — instead, declare checkmate
            statusMessage = piece.isWhite ? "White wins by checkmate!" : "Black wins by checkmate!"
            board[toRow][toCol] = piece
            board[fromRow][fromCol] = nil
            gameOver = true
            return
        }

        board[toRow][toCol] = piece
        board[fromRow][fromCol] = nil
    }
    

    func generateAllLegalMoves(isWhite: Bool) -> [Move] {
        var allMoves: [Move] = []

        for row in 0..<8 {
            for col in 0..<8 {
                guard let piece = board[row][col], piece.isWhite == isWhite else { continue }

                let legalMoves = generateLegalMoves(fromRow: row, col: col)
                for move in legalMoves {
                    allMoves.append(Move(from: (row, col), to: move))
                }
            }
        }

        return allMoves
    }

}
