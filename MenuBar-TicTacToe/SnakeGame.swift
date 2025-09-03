//
//  SnakeGame.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 27.08.2025.
//

import SwiftUI
import AppKit

final class SnakeGame: ObservableObject {
    struct Position: Equatable {
        var x: Int
        var y: Int
    }

    @Published var snake: [Position] = []
    @Published var food: Position = Position(x: 5, y: 5)
    @Published var direction: Direction = .right
    @Published var gridSize: Int = 10
    @Published var gameOver: Bool = false
    @Published var score: Int = 0

    enum Direction {
        case up, down, left, right
    }

    private var timer: Timer?

    init() { reset() }

    func reset() {
        snake = [Position(x: 5, y: 5)]
        direction = .right
        spawnFood()
        score = 0
        gameOver = false
        startTimer()
    }

    func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            self?.moveSnake()
        }
    }

    func stopTimer() { timer?.invalidate(); timer = nil }

    func changeDirection(_ newDirection: Direction) {
        switch (direction, newDirection) {
        case (.up, .down), (.down, .up), (.left, .right), (.right, .left):
            break
        default:
            break
        }
        if direction != newDirection {
               direction = newDirection
               moveSnake()
           }
    }

    private func moveSnake() {
        guard !gameOver else { return }
        var newHead = snake.first!
        switch direction {
        case .up: newHead.y -= 1
        case .down: newHead.y += 1
        case .left: newHead.x -= 1
        case .right: newHead.x += 1
        }

        if newHead.x < 0 || newHead.y < 0 || newHead.x >= gridSize || newHead.y >= gridSize || snake.contains(newHead) {
            gameOver = true
            stopTimer()
            return
        }

        snake.insert(newHead, at: 0)
        if newHead == food {
            score += 1
            spawnFood()
        } else {
            snake.removeLast()
        }
    }

    private func spawnFood() {
        var newFood: Position
        repeat {
            newFood = Position(x: Int.random(in: 0..<gridSize), y: Int.random(in: 0..<gridSize))
        } while snake.contains(newFood)
        food = newFood
    }
}

struct KeyCatcher: NSViewRepresentable {
    var keyDownHandler: (NSEvent) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            keyDownHandler(event)
            return nil
        }
        context.coordinator.monitor = monitor
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    class Coordinator {
        var monitor: Any?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }
}

struct SnakeView: View {
    @StateObject private var game = SnakeGame()
    var onBack:() -> Void = {}

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Spacer()
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                Text("Score: \(game.score)").font(.headline)
                Spacer()
            }

            VStack(spacing: 2) {
                ForEach(0..<game.gridSize, id: \.self) { y in
                    HStack(spacing: 2) {
                        ForEach(0..<game.gridSize, id: \.self) { x in
                            let pos = SnakeGame.Position(x: x, y: y)
                            let isHead = game.snake.first == pos
                            let isBody = game.snake.dropFirst().contains(pos)
                            let isFood = game.food == pos

                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(isHead ? Color.green.opacity(0.9) :
                                      isBody ? Color.green.opacity(0.7) :
                                      isFood ? Color.red.opacity(0.9) :
                                      Color.gray.opacity(0.1))
                                .overlay(
                                    isHead ?
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(Color.black.opacity(0.4), lineWidth: 1)
                                    : nil
                                )
                                .frame(width: 20, height: 20)
                                .shadow(color: isHead || isFood ? .black.opacity(0.2) : .clear, radius: 1, x: 0, y: 1)
                                .animation(.linear(duration: 0.15), value: game.snake)
                        }
                    }
                }
            }

            if game.gameOver {
                HStack{
                    Text("Game Over").font(.title2.bold())
                    Button("Restart") { game.reset() }
                }
            }
        }
        .padding()
        .frame(width: 250, height: 300)
        .background(
            KeyCatcher { event in
                switch event.keyCode {
                case 123: game.changeDirection(.left)
                case 124: game.changeDirection(.right)
                case 125: game.changeDirection(.down)
                case 126: game.changeDirection(.up)
                default: break
                }
            }
        )
    }
}

#Preview {
    SnakeView()
}
