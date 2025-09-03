//
//  TicTacToeView.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 21.08.2025.
//

import SwiftUI

struct TicTacToeView: View {
    @State private var game = TicTacToeGame()
    @Namespace private var anim
    @State private var isVsComputer = false
    @State private var showingSettings = false
    var onBack:() -> Void = {}

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: onBack){
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                
                Text("Tic-Tac-Toe")
                    .font(.headline)
                Spacer()
                Button(action: {
                    game.reset()
                }) {
                    Label("Reset", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(Color.red)
                        )
                        .foregroundColor(.white)
                }
                .buttonStyle(.plain)
            }
            .padding(.top)

            VStack(spacing: 6) {
                statusLine
                ZStack {
                    board
                    if let line = game.winningLine, let winner = game.winner {
                        WinningLineView(indices: line)
                            .trim(from: 0, to: 1)
                            .stroke(winner == .x ? Color.red : Color.blue,
                                    style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .shadow(color: (winner == .x ? Color.red : Color.blue).opacity(0.5),
                                    radius: 6, x: 0, y: 0)
                            .scaleEffect(game.animateLine ? 1.05 : 1.0)
                            .opacity(game.animateLine ? 1 : 0)
                            .animation(.easeInOut(duration: 0.6), value: game.animateLine)
                            .onAppear {
                                game.animateLine = true
                            }
                    }
                }
            }
            HStack{
                
                Button(action: { showingSettings = true }) {
                                    Label("Settings", systemImage: "gearshape.fill")
                                        .font(.headline)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.blue))
                                        .foregroundColor(.white)
                                }
                                .buttonStyle(.plain)
                                .sheet(isPresented: $showingSettings) {
                                    SettingsView(isPresented: $showingSettings, isVsComputer: $isVsComputer)
                                }
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(width: 230, height: 315)
    }

    private var statusLine: some View {
        Group {
            if let w = game.winner {
                Text("Winner: \(w.rawValue)")
                    .font(.subheadline)
                    .foregroundColor(.green)
            } else if game.isDraw {
                Text("Draw")
                    .font(.subheadline)
            } else {
                Text("Turn: \(game.current.rawValue)")
                    .font(.subheadline)
            }
        }
    }

    private var board: some View {
        VStack(spacing: 6) {
            ForEach(0..<3) { row in
                HStack(spacing: 6) {
                    ForEach(0..<3) { col in
                        let idx = row * 3 + col
                        CellView(
                            title: game.board[idx],
                            player: game.board[idx],
                            action: {
                                game.play(at: idx)
                                if isVsComputer {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                        game.playComputerIfNeeded()
                                    }
                                }
                            },
                            disabled: !game.board[idx].isEmpty || game.isFinished
                        )
                    }
                }
            }
        }
    }
}

private struct CellView: View {
    let title: String
    let player: String
    let action: () -> Void
    let disabled: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(Color.secondary.opacity(0.4), lineWidth: 1)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.primary.opacity(0.06))
                    )
                Text(title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(player == "X" ? .red : (player == "O" ? .blue : .primary))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .buttonStyle(.plain)
        .frame(width: 64, height: 64)
        .disabled(disabled)
    }
}

private struct WinningLineView: Shape {
    let indices: [Int]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard indices.count == 3 else { return path }

        let cellSize = rect.width / 3
        let offset: CGFloat = cellSize / 2

        let coords = indices.map { idx -> CGPoint in
            let row = idx / 3
            let col = idx % 3
            return CGPoint(
                x: CGFloat(col) * cellSize + offset,
                y: CGFloat(row) * cellSize + offset
            )
        }

        if let first = coords.first, let last = coords.last {
            path.move(to: first)
            path.addLine(to: last)
        }
        return path
    }
}
#Preview {
    TicTacToeView()
}
