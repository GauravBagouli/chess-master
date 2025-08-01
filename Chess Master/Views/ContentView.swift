import SwiftUI

struct ContentView: View {
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            VStack {
                ChessBoardView(viewModel: ChessViewModel())
                    .padding()
            }
            .navigationTitle("Chess Master")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Toggle(isOn: $isDarkMode) {
                        Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                            .foregroundColor(.yellow)
                    }
                    .toggleStyle(.switch)
                }
            }
        }
        // Force color scheme based on AppStorage setting
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}
