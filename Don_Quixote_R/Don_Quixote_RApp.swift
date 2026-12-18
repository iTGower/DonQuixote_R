//
//  DonQuixote-RApp.swift
//  DonQuixote-R
//
//  Created to remove com.apple.quarantine extended attribute from files
//

import SwiftUI

@main
struct Don_Quixote_RApp: App {
    @StateObject private var fileProcessor = FileProcessor()
    @State private var isLanguageSelectorPresented = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(fileProcessor)
                .sheet(isPresented: $isLanguageSelectorPresented) {
                    LanguageSelectorView()
                }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandMenu(NSLocalizedString("menu_language", comment: "Language menu")) {
                Button(NSLocalizedString("menu_select_language", comment: "Select Language menu item")) {
                    isLanguageSelectorPresented = true
                }
                .keyboardShortcut("l", modifiers: .command)
            }
        }
    }
}
