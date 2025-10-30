//
//  CrazyBurgerApp.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//


import SwiftUI

@main
struct CrazyBurgerApp: App {
    
    init() {
        // Precarica i suoni all'avvio dell'app per eliminare latenza
        _ = SoundManager.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
