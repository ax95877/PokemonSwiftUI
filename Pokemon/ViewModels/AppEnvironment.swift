//
//  AppEnvironment.swift
//  Pokemon
//
//  Created by Alex on 2026-04-26.
//

import Foundation
import Observation

// Mark : The data store, single source of truth, using @Observable to be able to automated state to be published and all views subscrobed will be reactive updated when state changes
@Observable
class AppEnvironment {
    /// Properties
    
    // MARK: States
    var pokemonList:[PokemonListItem]=[]
    /// Pokemon details will be cached into an array of dictionary which key is the pokemon id, and valur will be Pokemon detail
    var detailCache: [Int: PokemonDetail] = [:]
    /// fovarites will be Set of Pokemon IDs
    var favorites:Set<Int> = []
    
    /// Paging use inifinite scroll, the initial loading
    var isLoading: Bool=false
    var errorMessage:String?=nil
    
    /// True while a subsequent page is loading
    var isFetchNextPage:Bool=false
    
    /// Wether the API has more pages to offer
    private(set) var hasMore:Bool=true
    
    private let baseURL="https://pokeapi.co/api/v2/"
    private let pageSize=20
    private var currentOffset=0
    private var isFetching=false //guard against concurrent fetches
    
    
    /// Methods
    ///
    // Mark: - Fetch first page
    @MainActor
    func fetchPokemonList() async {
        guard pokemonList.isEmpty else{return}
        isLoading=true
        errorMessage=nil
        await loadPage()
        //print("Ther are \(pokemonList.count) pokemon is loaded")
        isLoading=false
    }
    // Mark: - Load page
    @MainActor
    private func loadPage() async{
        guard !isFetching else {return}
        isFetching=true
        defer { isFetching=false}
        do{
            let urlString="\(baseURL)pokemon?limit=\(pageSize)&offset=\(currentOffset)"
            guard let url=URL(string: urlString) else { throw URLError(.badURL)}
            
            let (data,_) = try await URLSession.shared.data(from:url)
            let response = try JSONDecoder().decode(PokemonListResponse.self, from: data)
            
            pokemonList.append(contentsOf: response.results)
            currentOffset+=response.results.count
            hasMore=response.next != nil

        }catch{
            if pokemonList.isEmpty{
                errorMessage="Failed to load Pokemon.Check your connection and try again."
            }
        }
    }
    //Mark: - fetchNextPage
    public func fetchNextPage() async{
        guard hasMore,!isFetching else{return}
        isFetchNextPage=true
        await loadPage()
        isFetchNextPage=false
    }
    //Mark: fetch detail (cached)
    @MainActor
    func fetchDetail(for item: PokemonListItem) async -> PokemonDetail?{
        if let cached=detailCache[item.id] {return cached}
        do{
            guard let url=URL(string: "\(baseURL)pokemon/\(item.id)")else{throw URLError(.badURL)}
            let (data, _)=try await URLSession.shared.data(from:url)
            let detail = try JSONDecoder().decode(PokemonDetail.self, from: data)
            detailCache[item.id]=detail
            return detail
        }catch{
            return nil
        }
    }
    
    // MARK: - Favorites
    func toggleFavorite(id:Int){
        if favorites.contains(id){
            favorites.remove(id)
        }else{
            favorites.insert(id)
        }
    }
    func isFavorite(id:Int)->Bool{
        favorites.contains(id)
    }
    // MARK : - Favorites Pokemon is the pokemon list filtered by ids in favorites
    var favoritePokemon:[PokemonListItem]{
        pokemonList.filter{
            favorites.contains($0.id)
        }
    }
    
    
    
    
}
