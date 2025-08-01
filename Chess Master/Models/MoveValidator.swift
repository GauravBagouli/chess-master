//
//  MoveValidator.swift
//  Chess Master
//
//  Created by Gaurav Bagouli on 01/08/25.
//

import Foundation

struct MoveValidator {
    static func legalMoves(for piece: ChessPiece, at position: (Int, Int), on board: Board) -> [(Int, Int)] {
        switch piece.type {
        case .pawn:
            return pawnMoves(piece, at: position, on: board)
        case .rook:
            return straightLineMoves(piece, at: position, on: board, directions: [(1,0), (-1,0), (0,1), (0,-1)])
        case .bishop:
            return straightLineMoves(piece, at: position, on: board, directions: [(1,1), (-1,-1), (1,-1), (-1,1)])
        case .queen:
            return straightLineMoves(piece, at: position, on: board, directions: [(1,0), (-1,0), (0,1), (0,-1), (1,1), (-1,-1), (1,-1), (-1,1)])
        case .king:
            return kingMoves(piece, at: position, on: board)
        case .knight:
            return knightMoves(piece, at: position, on: board)
        }
    }

    static func pawnMoves(_ piece: ChessPiece, at pos: (Int, Int), on board: Board) -> [(Int, Int)] {
        let direction = piece.isWhite ? -1 : 1
        var moves: [(Int, Int)] = []
        let (r, c) = pos

        let forward = (r + direction, c)
        if isInBounds(forward), board[forward.0][forward.1] == nil {
            moves.append(forward)
            if (piece.isWhite && r == 6) || (!piece.isWhite && r == 1) {
                let twoStep = (r + 2 * direction, c)
                if board[twoStep.0][twoStep.1] == nil {
                    moves.append(twoStep)
                }
            }
        }

        for dc in [-1, 1] {
            let attack = (r + direction, c + dc)
            if isInBounds(attack), let target = board[attack.0][attack.1], target.isWhite != piece.isWhite {
                moves.append(attack)
            }
        }

        return moves
    }

    static func straightLineMoves(_ piece: ChessPiece, at pos: (Int, Int), on board: Board, directions: [(Int, Int)]) -> [(Int, Int)] {
        var moves: [(Int, Int)] = []
        for (dr, dc) in directions {
            var r = pos.0 + dr
            var c = pos.1 + dc
            while isInBounds((r, c)) {
                if let target = board[r][c] {
                    if target.isWhite != piece.isWhite {
                        moves.append((r, c))
                    }
                    break
                }
                moves.append((r, c))
                r += dr
                c += dc
            }
        }
        return moves
    }

    static func knightMoves(_ piece: ChessPiece, at pos: (Int, Int), on board: Board) -> [(Int, Int)] {
        let jumps = [(2,1), (1,2), (-1,2), (-2,1), (-2,-1), (-1,-2), (1,-2), (2,-1)]
        return jumps.compactMap {
            let newPos = (pos.0 + $0.0, pos.1 + $0.1)
            guard isInBounds(newPos) else { return nil }
            if let target = board[newPos.0][newPos.1] {
                return target.isWhite != piece.isWhite ? newPos : nil
            }
            return newPos
        }
    }

    static func kingMoves(_ piece: ChessPiece, at pos: (Int, Int), on board: Board) -> [(Int, Int)] {
        let directions = [(1,0), (-1,0), (0,1), (0,-1), (1,1), (-1,-1), (1,-1), (-1,1)]
        return directions.compactMap {
            let newPos = (pos.0 + $0.0, pos.1 + $0.1)
            guard isInBounds(newPos) else { return nil }
            if let target = board[newPos.0][newPos.1] {
                return target.isWhite != piece.isWhite ? newPos : nil
            }
            return newPos
        }
    }

    static func isInBounds(_ pos: (Int, Int)) -> Bool {
        return (0..<8).contains(pos.0) && (0..<8).contains(pos.1)
    }
}

func isKingInCheck(isWhite: Bool, board: Board) -> Bool {
    // Locate king position
    guard let kingPosition = board.firstIndex(where: {
        $0.contains(where: { $0?.type == .king && $0?.isWhite == isWhite })
    }).flatMap({ row in
        board[row].firstIndex(where: { $0?.type == .king && $0?.isWhite == isWhite }).map { (row, $0) }
    }) else { return false }

    // Check if any opposing piece can move to the king’s square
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
