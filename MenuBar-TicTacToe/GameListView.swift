//
//  GameListView.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 25.08.2025.
//

import SwiftUI


enum GameType: String, CaseIterable, Identifiable{
    case tictactoe = "Tic-Tac-Toe"
    case wordle = "Wordle"
    case snake = "Snake"
    
    var id: String {rawValue}
    
    var icon:String{
        switch self{
            case .tictactoe: return "xmark.square"
            case .wordle: return "textformat.abc"
        case .snake: return "apple.logo"
        }
    }
}

struct GameListView: View {
    @Binding var selectedGame: GameType?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12){
            Text("Mini Games")
                .font(.headline)
                .padding(.bottom, 4)
            
            ForEach(GameType.allCases){game in
                Button(action: {selectedGame = game}){
                    HStack{
                        Image(systemName: game.icon)
                            .frame(width:22)
                        Text(game.rawValue)
                            .font(.subheadline)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
            Spacer()
            
            
            HStack{
                Button(action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    Label("Exit", systemImage: "xmark.circle.fill")
                        .font(.headline)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Color.red.opacity(0.1))
                        )
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .frame(width: 170, height: 250)
    }
}

#Preview {
    GameListView(selectedGame: .constant(nil))
        .frame(width: 170, height: 250)
}
