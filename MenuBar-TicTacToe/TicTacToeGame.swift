//
//  TicTacToeGame.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 21.08.2025.
//

import Foundation

enum Player: String {
    case x = "X"
    case o = "O"
}

struct TicTacToeGame {
    var board: [String] = Array(repeating: "", count: 9)
    var current: Player = .x
    var winner: Player? = nil
    var winningLine: [Int]? = nil
    var animateLine = false

    var isFinished: Bool {
        winner != nil || isDraw
    }

    var isDraw: Bool {
        board.allSatisfy { !$0.isEmpty } && winner == nil
    }

    mutating func play(at index: Int) {
        guard board[index].isEmpty, !isFinished else { return }
        board[index] = current.rawValue
        checkWinner()
        if !isFinished {
            current = (current == .x ? .o : .x)
        }
    }

    mutating func playComputerIfNeeded() {
        guard current == .o, !isFinished else { return }

        if let winIndex = findWinningMove(for: .o) {
            play(at: winIndex); return
        }

        if let blockIndex = findWinningMove(for: .x) {
            play(at: blockIndex); return
        }

        let empty = board.indices.filter { board[$0].isEmpty }
        if let randomIndex = empty.randomElement() {
            play(at: randomIndex)
        }
    }

    private func findWinningMove(for player: Player) -> Int? {
        let wins = [
            [0,1,2],[3,4,5],[6,7,8],
            [0,3,6],[1,4,7],[2,5,8],
            [0,4,8],[2,4,6]
        ]

        for line in wins {
            let values = line.map { board[$0] }
            if values.filter({ $0 == player.rawValue }).count == 2,
               values.contains("") {
                return line.first(where: { board[$0].isEmpty })
            }
        }
        return nil
    }

    private mutating func checkWinner() {
        let wins = [
            [0,1,2],[3,4,5],[6,7,8],
            [0,3,6],[1,4,7],[2,5,8],
            [0,4,8],[2,4,6]
        ]

        for line in wins {
            let vals = line.map { board[$0] }
            if vals.allSatisfy({ $0 == "X" }) {
                winner = .x; winningLine = line; return
            }
            if vals.allSatisfy({ $0 == "O" }) {
                winner = .o; winningLine = line; return
            }
        }
    }

    mutating func reset() {
        board = Array(repeating: "", count: 9)
        current = .x
        winner = nil
        winningLine = nil
        animateLine = false
    }
}
