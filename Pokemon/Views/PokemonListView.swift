//
//  PokemonListView.swift
//  Pokemon
//
//  Created by Alex on 2026-04-26.
//

import SwiftUI

struct PokemonListView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var selectedTab: Tab = .all
    @State private var searchText:String=""
    
    enum Tab{case all, favorites}
    
    // Mark : DisplayList will be full or favorite & be filtered
    private var displayList: [PokemonListItem]{
        let source=selectedTab == .favorites ? env.favoritePokemon: env.pokemonList
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty {return source}
        let query=searchText.lowercased()
        return source.filter{
            $0.name.contains(query) || String($0.id).contains(query)
        }
    }
    
    var body: some View {
        NavigationStack{
            ZStack{
                // Background gradient
                LinearGradient(
                    colors: [Color(hex:"#1a1a2e"), Color(hex:"#16213e"), Color(hex:"#0f3460")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                //Header, TabBar, SearchBar and List
                VStack(spacing:0){
                    headerView
                    tabBar
                    searchBar
                    contentView
                }
               
            }
            .task {
                await env.fetchPokemonList()
            }
        }
        
        
    }
    // MARK: - Header
    private var headerView: some View{
        HStack(spacing:12){
            //Pokemon icon
            ZStack{
                Circle()
                    .fill(Color.red)
                    .frame(width:44,height:44)
                Circle()
                    .fill(Color.white)
                    .frame(width:18,height:18)
                Circle()
                    .stroke(Color.white,lineWidth: 3)
                    .frame(width:44,height:44)
                Rectangle()
                    .fill(Color.white)
                    .frame(width:44,height:3)
                
            }
            .frame(width:44,height:44)
            .clipShape(Circle())
            .shadow(color: .red.opacity(0.4),radius: 3)
            
            ///Title & Subtitle
            VStack(alignment:.leading,spacing:2){
                ///Title : Pokedex
                Text("Pokedex")
                    .font(.system(size:28,weight:.heavy,design:.rounded))
                    .foregroundStyle(.white)
                Text(env.hasMore
                     ? "\(env.pokemonList.count) Pokemon loaded..."
                     : "\(env.pokemonList.count) Pokemon . All loaded"
                )
                .font(.system(size:12, weight:.medium))
                .foregroundStyle(.white.opacity(0.55))
            }
            
            ///Space
            Spacer()
            
            // Favorite count badge
            if(!env.favorites.isEmpty){
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "star.fill")
                        .font(.system(size:22))
                        .foregroundStyle(Color.yellow)
                    Text("\(env.favorites.count)")
                        .font(.system(size:10,weight:.bold))
                        .foregroundStyle(.black)
                        .padding(3)
                        .background(Circle().fill(Color.yellow))
                        .offset(x:6, y:-6)

                }
            }
        }
        .padding(.horizontal,20)
        .padding(.top,12)
        .padding(.bottom,16)
    }
    // Mark: -TabBar
    private var tabBar:some View{
        HStack(spacing:0){
            tabButton(title:"All", icon:"square.grid.2x2",tab:.all)
            tabButton(title:"Favorites", icon:"star",tab:.favorites)
        }
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal,20)
        .padding(.bottom,12)

    }
    @ViewBuilder
    private func tabButton(title:String,icon:String,tab:Tab)->some View{
        let isSelected=selectedTab==tab
        Button{
            withAnimation(.spring(response:0.3,dampingFraction:0.7)){
                selectedTab=tab
            }
        }label:{
            HStack(spacing:0){
                Image(systemName: isSelected ? icon + ".fill": icon
                ).font(.system(size:13,weight:.semibold))
                Text(title)
                    .font(.system(size:14,weight:.semibold))
                if tab == .favorites && !env.favorites.isEmpty {
                    Text("\(env.favorites.count)")
                        .font(.system(size:11,weight:.bold))
                        .padding(.horizontal,6)
                        .padding(.vertical,2)
                        .background(Capsule().fill(Color.yellow.opacity(0.9)))
                        .foregroundStyle(Color.black)
                }
            }
            .frame(maxWidth:.infinity)
            .padding(.vertical,10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.white.opacity(0.15):Color.clear)
            )
            .foregroundStyle(isSelected ? Color.white:Color.white.opacity(0.45))
        }
        .buttonStyle(.plain)
        .padding(4)
    }
    // Mark: -searchBar
    private var searchBar : some View{
        HStack(spacing:10){
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.5))
            TextField("",text:$searchText,prompt: Text("Search by name or #").foregroundStyle(.white.opacity(0.5)))
                .foregroundStyle(.white)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !searchText.isEmpty{
                Button{
                    searchText=""
                }label:{
                    Image(systemName:"xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.5))
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal,14)
        .padding(.vertical,10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.12),lineWidth:1)
                )
        )
        .padding(.horizontal,20)
        .padding(.bottom,14)
    }
    // Mark: -ContentView
    @ViewBuilder
    private var contentView : some View{
        ///Check paging status: loading and error first, then display list
        if env.isLoading{
            Spacer()
            VStack(spacing:16){
                ProgressView()
                    .scaleEffect(1.4)
                    .tint(.white)
                Text("Loading ...")
                    .font(.system(size:15, weight:.medium))
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
        }else if let error=env.errorMessage{
            Spacer()
            VStack(spacing:12){
                Image(systemName:"wifi.splash")
                    .font(.system(size:44))
                    .foregroundStyle(.white.opacity(0.7))
                Text(error)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.horizontal,30)
                Button("Retry"){
                    Task{
                        await env.fetchPokemonList()
                    }
                }.buttonStyle(.borderedProminent)
                    .tint(.red)
            }
            Spacer()
        } else if displayList.isEmpty{
            Spacer()
            VStack(spacing:12){
                Image(systemName: selectedTab == .favorites ? "star.slash" : "magnifyingglass")
                    .font(.system(size: 44))
                    .foregroundStyle(.white.opacity(0.4))
                Text(selectedTab == .favorites ? "No favorite yet.\nTap on any Pokemon to save it here!" : "No pokemon match \(searchText)")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.horizontal,30)
            }
            Spacer()
        }else{
            ScrollView{
                LazyVStack(spacing:12){
                    ForEach(displayList){item in
                        NavigationLink(destination: PokemonDetailView(item:item)) {
                            PokemonCardView(item:item,isFavorite: env.isFavorite(id: item.id),onToggleFavorite: {env.toggleFavorite(id: item.id)})
                                //.environment(env)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    // Infinite-scroll trigger - only active when Tab on all
                    if selectedTab == .all && searchText.trimmingCharacters(in: .whitespaces).isEmpty{
                        infiniteScrollTrigger
                    }
                    
                }
                .padding(.horizontal,20)
                .padding(.bottom,30)
            }
        }
    }
    //Mark: infinite Scroll Trigger
    @ViewBuilder
    private var infiniteScrollTrigger: some View{
        /// Show spinner if fetching; Show loaded all if not has more; else fetch next
        if env.isFetchNextPage{
            HStack(spacing:10){
                ProgressView()
                    .scaleEffect(0.85)
                    .tint(.white.opacity(0.7))
                Text("Loading more...")
                    .font(.system(size:13,weight:.medium))
                    .foregroundStyle(.white.opacity(0.45))
            }.frame(maxWidth:.infinity)
                .padding(.vertical,18)
        } else if !env.hasMore {
            HStack(spacing:6){
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size:13))
                    .foregroundStyle(Color.green.opacity(0.8))
                Text("All \(env.pokemonList.count) Pokemon loaded.")
                    .font(.system(size:12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.4))
            }
            .padding(.horizontal,16)
            .padding(.vertical,8)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        Capsule().stroke(Color.white.opacity(0.1))
                    )
            )
            .frame(maxWidth:.infinity)
            .padding(.vertical,14)
            
        }else{
            Color.clear
                .frame(width:60)
                .onAppear{
                    Task {await env.fetchNextPage()}
                }
        }
    }
    
}

#Preview {
    PokemonListView()
        .environment(AppEnvironment())
}
