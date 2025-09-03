//
//  MenuBar_TicTacToeApp.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 21.08.2025.
//

import SwiftUI

@main
struct MenuBar_TicTacToeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        Settings { EmptyView() }
    }
}
