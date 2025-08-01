//
//  Board.swift
//  Chess Master
//
//  Created by Gaurav Bagouli on 01/08/25.
//

import Foundation

typealias Board = [[ChessPiece?]]

func initialBoardSetup() -> Board {
    var board: Board = Array(repeating: Array(repeating: nil, count: 8), count: 8)

    let backRow: [PieceType] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]

    for i in 0..<8 {
        board[0][i] = ChessPiece(type: backRow[i], isWhite: false) // black
        board[1][i] = ChessPiece(type: .pawn, isWhite: false)

        board[6][i] = ChessPiece(type: .pawn, isWhite: true) // white
        board[7][i] = ChessPiece(type: backRow[i], isWhite: true)
    }

    return board
}
