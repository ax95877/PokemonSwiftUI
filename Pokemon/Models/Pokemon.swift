//
//  Pokemon.swift
//  Pokemon
//
//  Created by Alex on 2026-04-25.
//

import Foundation

// MARK: - List Endpoint models

struct PokemonListResponse: Codable{
    let count:Int
    let next: String?
    let results: [PokemonListItem]
}
struct PokemonListItem : Codable,Identifiable{
    let name:String
    let url:String
    
    /// ID is a calculated field derived from url
    var id: Int{
        Int(url.split(separator: "/").last ?? "0") ?? 0
    }
}

// MARK: - Detail Endpoint model
struct PokemonDetail:Codable,Identifiable{
    let id:Int
    let name:String
    let height: Int
    let weight: Int
    let baseExperience: Int?
    let sprites: PokemonSprites
    let types:[PokemonTypeSlot]
    let stats: [PokemonStatSlot]
    let abilities: [PokemonAbilitySlot]
    
    enum CodingKeys: String,CodingKey{
        case id,name, height,weight, sprites,types,stats, abilities
        case baseExperience="base_experience"
    }
    
    /// Calculated properties for PokemonDetail
    
    /// Capitalised display name
    var displayName: String{
        name.capitalized
    }
    /// First type, used for colour themeing
    var primaryTypeName: String {types.first?.type.name ?? "normal"}
    /// Formatted height string (dm -> m)
    var heightString: String{
        let metres =  Double(height) / 10.0
        return String(format : "%.1f m", metres)
    }
    /// Formatted weight string (hg -> kg)
    var weightString: String {
        let kilograms = Double(weight) / 10.0
        return String(format: "%.1f kg",kilograms)
    }
    
    /// Official artwork URL (fallback to first_default)
    var artworkURL:URL? {
        if let urlString = sprites.other?.officialArtwork.frontDefault,
           let url=URL(string: urlString){
            return url
        }
        if let urlString=sprites.frontDefault,
           let url=URL(string:urlString){
            return url
        }
        return nil
    }
}


// MARK: - Detail Endpoint model Sub types
struct PokemonSprites: Codable{
    let frontDefault: String?
    let other: OtherSprites?
    enum CodingKeys: String, CodingKey{
        case frontDefault = "front_default"
        case other
    }
}
struct OtherSprites: Codable {
    let officialArtwork: OfficialArtWork
    
    enum CodingKeys: String, CodingKey {
        case officialArtwork = "official-artwork"
    }
}

struct OfficialArtWork: Codable {
    let frontDefault: String?
    enum CodingKeys: String, CodingKey{
        case frontDefault = "front_default"
    }
}

struct PokemonTypeSlot: Codable{
    let slot:Int
    let type: NamedResource
}
struct NamedResource: Codable{
    let name: String
    let url: String
}
struct PokemonStatSlot: Codable{
    let baseStat:Int
    let stat: NamedResource
    enum CodingKeys: String, CodingKey {
        case baseStat = "base_stat"
        case stat
    }
}
struct PokemonAbilitySlot : Codable{
    let ability: NamedResource
    let isHidden:Bool
    enum CodingKeys: String, CodingKey{
        case ability
        case isHidden = "is_hidden"
    }
}




