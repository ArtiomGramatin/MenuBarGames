//
//  PopoverView.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 25.08.2025.
//

import SwiftUI

struct PopoverView: View {
    @State private var selectedGame: GameType? = nil
    var body: some View {
        if let game = selectedGame{
            switch game{
            case .tictactoe:
                TicTacToeView(onBack: {selectedGame = nil})
            
            case .wordle:
                WordleView(onBack: {selectedGame = nil})
                
            case .snake:
                SnakeView(onBack: {selectedGame = nil})
            }
        }
        else {
            GameListView(selectedGame: $selectedGame)
        }
    }
}

#Preview {
    PopoverView()
}
