//
//  ContentView.swift
//  Pokemon
//
//  Created by Alex on 2026-04-25.
//

import SwiftUI

struct ContentView: View {
    @Environment(AppEnvironment.self) private var env
    var body: some View {
        PokemonListView()
            .environment(env)
    }
}

#Preview {
    ContentView()
}
