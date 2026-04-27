//
//  PokemonViewModel.swift
//  Pokemon
//
//  Created by Alex on 2026-04-26.
//
import Foundation
import Observation

@Observable
class PokemonViewModel{
    let listItem:PokemonListItem
    var detail:PokemonDetail?=nil
    
    var isLoading:Bool=false
    init(listItem:PokemonListItem){
        self.listItem=listItem
    }
    @MainActor
    func loadDetail(env:AppEnvironment) async{
        guard detail==nil, !isLoading else{return}
        isLoading=true
        detail=await env.fetchDetail(for:listItem)
        //print("From viewmodel , the current detail is \(detail)")
        isLoading=false
    }
    
}

