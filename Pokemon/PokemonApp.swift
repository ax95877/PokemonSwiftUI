//
//  PokemonApp.swift
//  Pokemon
//
//  Created by Alex on 2026-04-25.
//

import SwiftUI

@main
struct PokemonApp: App {
    @State private var environment =  AppEnvironment()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(environment)
        }
    }
}
