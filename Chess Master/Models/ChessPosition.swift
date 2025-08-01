//
//  ChessPosition.swift
//  Chess Master
//
//  Created by Gaurav Bagouli on 01/08/25.
//

import Foundation

typealias Board = [[ChessPiece?]]

func initialBoardSetup() -> Board {
    let backRank: [PieceType] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]
    
    var board: Board = Array(repeating: Array(repeating: nil, count: 8), count: 8)
    
    for i in 0..<8 {
        board[0][i] = ChessPiece(type: backRank[i], isWhite: false)
        board[1][i] = ChessPiece(type: .pawn, isWhite: false)
        board[6][i] = ChessPiece(type: .pawn, isWhite: true)
        board[7][i] = ChessPiece(type: backRank[i], isWhite: true)
    }
    return board
}
