//
//  PokemonCardView.swift
//  Pokemon
//
//  Created by Alex on 2026-04-26.
//

import SwiftUI

struct PokemonCardView: View {
    let item: PokemonListItem
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    @Environment(AppEnvironment.self) private var env
    @State private var vm: PokemonViewModel

    // Custom initializer to avoid requiring callers to pass `vm` and to make the init accessible
    init(item: PokemonListItem, isFavorite: Bool, onToggleFavorite: @escaping () -> Void) {
        self.item = item
        self.isFavorite = isFavorite
        self.onToggleFavorite = onToggleFavorite
        // Initialize @State using the projected wrapper
        // Create a placeholder ViewModel; On initialization stage, environment
        //  isn't available yet here, so construct with item, there's constructor
        //  init(listItem:PokemonListItem) -- PokemonViewModel(listItem: item)
        self._vm = State(initialValue: PokemonViewModel(listItem: item))
        }
    private var typeColor:Color{
        guard let typeName=vm.detail?.primaryTypeName else {return Color.gray}
        return Color(hex: typeName.pokemonTypeColour)
    }
    

    var body: some View {
        HStack(spacing:0){
            // Left accent bar
            Rectangle()
                .fill(typeColor)
                .frame(width:5)
            HStack(alignment:.center,spacing:15){
                // artWork
                artworkView
                    .frame(width:90,height:90)
                // Info
                VStack(alignment:.leading,spacing:5){
                    // number
                    Text(String(format:"#%03d",item.id))
                        .font(.system(size: 11,weight:.semibold,design: .monospaced))
                        .foregroundStyle(.secondary)
                    // Name
                    Text(vm.detail?.displayName  ?? item.name.capitalized)
                        .font(.system(size: 18,weight:.bold))
                        .foregroundStyle(.primary)
                    // Type badge
                    if let types=vm.detail?.types{
                        HStack(spacing:4){
                            ForEach(types, id:\.slot){slot in
                                TypeBadge(typeName: slot.type.name)
                            }
                        }
                    }
                    else{
                        // Skeleton placeholder
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.15))
                            .frame(width:60, height:20)
                    }
                    // Stats
                    if let detail=vm.detail{
                        HStack(spacing:12){
                            /// Height
                            StatPill(icon:"ruler", label: detail.heightString)
                            /// Weight
                            StatPill(icon:"scalemass",label:detail.weightString)
                        }
                        .padding(.top,2)
                    }
                    
                }
                // Space
                Spacer()
                
                //Favorite Button
                Button(action:onToggleFavorite){
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.system(size:18,weight:.semibold))
                        .foregroundStyle(isFavorite ? Color.yellow:Color.gray.opacity(0.5))
                        .padding(10)
                        .background(
                            Circle()
                                .fill(isFavorite ? Color.yellow.opacity(0.15) : Color.gray.opacity(0.15))
                        )
                }
                .buttonStyle(.plain)
                .padding(.trailing,14)
                
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color:typeColor.opacity(0.17), radius:8, x:0,y:3)
        .task{
            await vm.loadDetail(env: env)
        }
 
    }
    //MARK: -ArtWork
    @ViewBuilder
    private var artworkView: some View{
        //let _ = print("The current pokemon item Detail is \(vm.detail)")
        if vm.isLoading {
            ZStack{
                Circle()
                    .fill(typeColor.opacity(0.12))
                ProgressView()
                    .tint(typeColor)
            }
        } else if let url=vm.detail?.artworkURL{
            AsyncImage(url: url){ phase in
                switch phase{
                case .success(let image):
                    image
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .shadow(color: typeColor.opacity(0.4),radius: 6,x:0, y:3)
                        .transition(.opacity.animation(.easeInOut(duration: 0.25)))
                case .failure:
                    pokeBallPlaceHolder
                default:
                    Circle()
                        .fill(typeColor.opacity(0.25))
                        .overlay(ProgressView().tint(typeColor))
                }
            }
        }else{
            pokeBallPlaceHolder
        }
    }
    
    //MARK: - pokeBallPlaceHolder
    private var pokeBallPlaceHolder :some View{
        Circle()
            .fill(typeColor.opacity(0.25))
            .overlay(
                Image(systemName: "circle.dashed")
                    .resizable()
                    .scaledToFit()
                    .padding(22)
                    .foregroundStyle(typeColor.opacity(0.5))
            )
    }
    
    
    
    //MARK: - StatPill
    struct StatPill:View{
        let icon: String
        let label:String
        var body: some View{
            HStack(spacing:3){
                Image(systemName: icon)
                    .font(.system(size: 9,weight:.medium))
                    .foregroundStyle(.secondary)
                Text(label)
                    .font(.system(size: 11,weight:.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal,7)
            .padding(.vertical,3)
            .background(
                Capsule()
                    .fill(Color.gray.opacity(0.1))
            )
        }
    }
}

#Preview {
    PokemonCardView(
        item: PokemonListItem(name: "bulbasau", url: "https://pokeapi.co/api/v2/pokemon/1"),
        isFavorite: true,
        onToggleFavorite: {}
    )
    .environment(AppEnvironment())
}
