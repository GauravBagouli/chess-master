import SwiftUI

struct ChessBoardView: View {
    @ObservedObject var viewModel: ChessViewModel
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<8, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { col in
                        SquareView(
                            row: row,
                            col: col,
                            piece: viewModel.board[row][col],
                            isHighlighted: viewModel.legalMoves.contains(where: { $0 == (row, col) }),
                            colorScheme: colorScheme,
                            onTap: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    viewModel.selectSquare(row: row, col: col)
                                }
                            }
                        )
                    }
                }
            }

            if let message = viewModel.statusMessage {
                Text(message)
                    .font(.headline)
                    .foregroundColor(.red)
                    .padding(.top, 10)
                    .transition(.opacity)
            }
        }
    }
}
