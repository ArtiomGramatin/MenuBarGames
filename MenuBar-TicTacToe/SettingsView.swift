//
//  SettingsView.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 21.08.2025.
//

import SwiftUI

struct SettingsView: View {
    @Binding var isPresented: Bool   // <-- add this
    @Binding var isVsComputer: Bool

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                        .font(.title2)
                }
                .buttonStyle(.plain)
            }

            Text("Settings")
                .font(.headline)

            Toggle("Play vs Computer", isOn: $isVsComputer)

            Spacer()
        }
        .padding()
        .frame(width: 200, height: 150)
    }
}
