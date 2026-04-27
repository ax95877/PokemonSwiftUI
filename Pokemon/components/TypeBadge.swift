//
//  TypeBadge.swift
//  Pokemon
//
//  Created by Alex on 2026-04-27.
//

import Foundation
import SwiftUI
//MARK: - TypeBadge
struct TypeBadge:View{
    let typeName:String
    var body: some View{
        Text(typeName.capitalized)
            .font(.system(size:10,weight:.bold))
            .foregroundStyle(.white)
            .padding(.horizontal,8)
            .padding(.vertical,3)
            .background(
                Capsule()
                    .fill(Color(hex:typeName.pokemonTypeColour))
            )
    }
}
