//
//  SquareView.swift
//  Chess Master
//
//  Created by Gaurav Bagouli on 01/08/25.
//

import SwiftUI

struct SquareView: View {
    let row: Int
    let col: Int
    let piece: ChessPiece?
    let isHighlighted: Bool
    let colorScheme: ColorScheme
    let onTap: () -> Void

    var body: some View {
        ZStack {
            Rectangle()
                .fill(squareColor(row: row, col: col))
            if let piece = piece {
                Image(pieceImageName(for: piece))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding(4)
                    .id("\(piece.id)-\(row)-\(col)") // Needed for animation
                    .transition(.scale)
                    .animation(.easeInOut(duration: 0.3), value: piece.id)
            }
        }
        .overlay(isHighlighted ? Color.green.opacity(0.3) : Color.clear)
        .onTapGesture(perform: onTap)
        .frame(width: 44, height: 44)
    }

    func squareColor(row: Int, col: Int) -> Color {
        let isLightSquare = (row + col).isMultiple(of: 2)
        return isLightSquare
            ? (colorScheme == .dark ? .gray.opacity(0.3) : .white)
            : (colorScheme == .dark ? .black.opacity(0.6) : .blue.opacity(0.3))
    }

    func pieceImageName(for piece: ChessPiece) -> String {
        return "\(piece.isWhite ? "White" : "Black")_\(piece.type.rawValue.capitalized)"
    }
}
