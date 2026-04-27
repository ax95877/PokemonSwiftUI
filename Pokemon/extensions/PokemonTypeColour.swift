//
//  PokemonTypeColour.swift
//  Pokemon
//
//  Created by Alex on 2026-04-26.
//

// MARK: Type colour mapping

extension String{
    /// SwiftUI-friendly hex colour for a pokemon type
    var pokemonTypeColour: String {
        switch self{
        case "fire": return "#FF6B35"
        case "water": return "#4F94CD"
        case "grass": return "#6dB33F"
        case "electric": return "#F7D02C"
        case "psychic": return "#F95587"
        case "ice": return "#96D9D6"
        case "dragon": return "#6F35FC"
        case "dark": return "#705746"
        case "fairy":    return "#D685AD"
        case "fighting": return "#C22E28"
        case "flying":   return "#A98FF3"
        case "poison":   return "#A33EA1"
        case "ground":   return "#E2BF65"
        case "rock":     return "#B6A136"
        case "bug":      return "#A6B91A"
        case "ghost":    return "#735797"
        case "steel":    return "#B7B7CE"
        default: return "#A8A77A"
        }
    }
}
