//
//  WordleLog.swift
//  MenuBar-Wordle
//
//  Created by Artiom Gramatin on 25.08.2025.
//

import SwiftUI
import Foundation

enum TileState {
    case empty, correct, present, absent
    
    var color: Color {
        switch self {
        case .empty:   return Color.primary.opacity(0.08)
        case .correct: return .green
        case .present: return .yellow
        case .absent:  return .gray.opacity(0.5)
        }
    }
}

final class WordProvider {
    static let shared = WordProvider()
    private(set) var words: [String]

    private init() {
        if let url = Bundle.main.url(forResource: "words", withExtension: "txt"),
           let text = try? String(contentsOf: url, encoding: .utf8) {
            let cleaned = text
                .components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }
                .filter { $0.count == 5 && $0.allSatisfy(\.isLetter) }
            words = cleaned.isEmpty ? Self.fallback : cleaned
        } else {
            words = Self.fallback
        }
    }

    func randomWord() -> String {
        words.randomElement() ?? "APPLE"
    }

    func isValid(_ guess: String) -> Bool {
        words.contains(guess)
    }

    private static let fallback = ["APPLE","SWIFT","CLOUD","BOARD","LIGHT"]
}

@MainActor
final class WordleVM: ObservableObject {
    @Published var secretWord: String = ""
    @Published var grid = [[Character]](repeating: [Character](repeating: " ", count: 5), count: 6)
    @Published var states = [[TileState]](repeating: [TileState](repeating: .empty, count: 5), count: 6)
    @Published var row = 0
    @Published var col = 0
    @Published var message = ""
    @Published var gameOver = false
    
    private var targetLetters: [Character:Int] = [:]
    
    init() { reset() }
    
    func reset() {
        secretWord = WordProvider.shared.randomWord()
        targetLetters = [:]
        for ch in secretWord {
            targetLetters[ch, default: 0] += 1
        }
        for r in 0..<6 {
            for c in 0..<5 {
                grid[r][c] = " "
                states[r][c] = .empty
            }
        }
        row = 0
        col = 0
        message = ""
        gameOver = false
    }
    
    
    
    func type(_ c: Character) {
        guard !gameOver, col < 5 else { return }
        grid[row][col] = c
        col += 1
    }
    
    func backspace() {
        guard !gameOver, col > 0 else { return }
        col -= 1
        grid[row][col] = " "
    }
    
    func submit() {
        guard !gameOver, col == 5 else { return }
        let guess = String(grid[row])
        
        guard WordProvider.shared.isValid(guess) else {
            message = "Not in word list!"
            return
        }
        
        var mark = [TileState](repeating: .absent, count: 5)
        var freq = targetLetters
        for i in 0..<5 {
            let g = grid[row][i]
            if g == Array(secretWord)[i] {
                mark[i] = .correct
                freq[g]! -= 1
            }
        }
        for i in 0..<5 {
            let g = grid[row][i]
            if mark[i] == .absent, let count = freq[g], count > 0 {
                mark[i] = .present
                freq[g]! -= 1
            }
        }
        states[row] = mark
        if guess == secretWord {
            message = "You won!"
            gameOver = true
        } else if row == 5 {
            message = "Word was \(secretWord)!"
            gameOver = true
        } else {
            row += 1
            col = 0
        }
    }
}

import AppKit

struct WordleKeyCatcher: NSViewRepresentable {
    var onKeyPress: (String) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = WordleKeyCatcherView()
        view.onKeyPress = onKeyPress
        DispatchQueue.main.async { view.window?.makeFirstResponder(view) }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

final class WordleKeyCatcherView: NSView {
    var onKeyPress: ((String) -> Void)?

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        if let chars = event.charactersIgnoringModifiers {
            switch event.keyCode {
            case 36: onKeyPress?("ENTER")     // ⏎
            case 51: onKeyPress?("BACKSPACE") // ⌫
            default:
                for ch in chars.uppercased() {
                    if ch.isLetter {
                        onKeyPress?(String(ch))
                    }
                }
            }
        }
    }
}
