//
//  AppDelegate.swift
//  MenuBar-TicTacToe
//
//  Created by Artiom Gramatin on 21.08.2025.
//

import Cocoa
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let popover = NSPopover()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        setupPopover()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem.button else { return }
        button.image = NSImage(systemSymbolName: "gamecontroller", accessibilityDescription: nil)
        button.image?.isTemplate = true
        button.action = #selector(togglePopover(_:))
        button.target = self
    }

    private func setupPopover() {
        let contentView = PopoverView()
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 230, height: 260)
        popover.contentViewController = NSHostingController(rootView: contentView)
    }

    @objc private func togglePopover(_ sender: Any?) {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.becomeKey()
        }
    }
}
