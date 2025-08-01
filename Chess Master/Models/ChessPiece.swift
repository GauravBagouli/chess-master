//
//  ChessPiece.swift
//  Chess Master
//
//  Created by Gaurav Bagouli on 01/08/25.
//

import Foundation

enum PieceType: String {
    case king, queen, rook, bishop, knight, pawn
}

struct ChessPiece: Identifiable {
    let id = UUID()
    let type: PieceType
    let isWhite: Bool
}

extension ChessPiece {
    var imageName: String {
        return "\(isWhite ? "White" : "Black")_\(type.rawValue.capitalized)"
    }
}
