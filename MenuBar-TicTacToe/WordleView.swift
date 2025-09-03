//
//  WordleView.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 25.08.2025.
//

import SwiftUI

struct WordleView: View {
    @StateObject private var vm = WordleVM()
    @FocusState private var isKeyboardFocused: Bool   // keep focus for hidden input
    @State private var typedText = ""

    var onBack: () -> Void = {}
    private let rows = ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Spacer()
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)

                Text("Wordle")
                    .font(.headline)
                    .padding(.vertical, 6)

                Spacer()

                if vm.gameOver {
                    Button(action: { vm.reset() }) {
                        Text("Play Again")
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .font(.callout.bold())
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(Color.red.opacity(0.8))
                            )
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
            }

            // Game Grid
            VStack(spacing: 4) {
                ForEach(0..<6, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<5, id: \.self) { c in
                            let letter = vm.grid[r][c]
                            let state = vm.states[r][c]

                            Text(String(letter))
                                .font(.title2.bold())
                                .frame(width: 42, height: 42)
                                .background(state.color)
                                .foregroundColor(.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
            }

            // On-screen keyboard
            VStack(spacing: 5) {
                ForEach(rows, id: \.self) { row in
                    HStack(spacing: 3) {
                        ForEach(Array(row), id: \.self) { key in
                            Button {
                                vm.type(key)
                            } label: {
                                Text(String(key))
                                    .padding(8)
                                    .font(.callout.bold())
                                    .background(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(Color.gray.opacity(0.3))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                // Enter / Backspace row
                HStack(spacing: 6) {
                    Spacer()

                    Button(action: vm.submit) {
                        Text("Enter")
                            .font(.callout.bold())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(Color.blue.opacity(0.8))
                            )
                    }
                    .buttonStyle(.plain)

                    if !vm.message.isEmpty {
                        Text(vm.message)
                            .foregroundColor(.primary)
                            .font(.subheadline)
                    } else {
                        Spacer()
                    }

                    Button(action: vm.backspace) {
                        Image(systemName: "delete.left")
                            .font(.callout.bold())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(Color.red.opacity(0.8))
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
            }
            .padding(.top, 4)
        }
        .padding()
        .frame(width: 310, height: 490)
        .background(Color.clear)
        .onAppear {
            isKeyboardFocused = true
        }
        .background(
            WordleKeyCatcher { key in
                switch key {
                case "ENTER": vm.submit()
                case "BACKSPACE": vm.backspace()
                default: vm.type(Character(key))
                }
            }
        )
    }
}
#Preview {
    WordleView()
}
