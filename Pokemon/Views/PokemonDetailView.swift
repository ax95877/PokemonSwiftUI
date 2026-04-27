//
//  PokemonDetailView.swift
//  Pokemon
//
//  Created by Alex on 2026-04-26.
//

import SwiftUI

struct PokemonDetailView: View {
    let item: PokemonListItem
    @Environment(AppEnvironment.self) private var env
    @State private var detail: PokemonDetail?=nil
    @State private var isLoading:Bool=false
    @State private var animateStats:Bool=false
    
    private var isFavorite:Bool{ env.isFavorite(id: item.id)}
    private var primaryColor:Color{
        guard let typeName=detail?.primaryTypeName else{return Color(hex:"#0f3460")}
        return Color(hex: typeName.pokemonTypeColour)
    }
    var body: some View {
        ZStack{
            //Full screen background
            LinearGradient(colors: [primaryColor.opacity(0.85),Color(hex:"#1a1a2e"),Color(hex:"#0f3460")], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: primaryColor)
            // Decorative background ring
            Circle()
                .stroke(Color.white.opacity(0.05),lineWidth: 80)
                .frame(width:400,height:400)
                .offset(x:120,y:-160)
            //Content
            if isLoading{
                loadingView
            } else if let detail {
                contentScrollView(detail:detail)
            }
            
            
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar{ toolbarContent}
        .toolbarBackground(.hidden, for: .navigationBar)
        .task{await loadDetail()}
    }
    
    //MARK: - ToolbarConten
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent{
        ToolbarItem(placement: .navigationBarLeading) {
            Text(String(format:"#%03d",item.id))
                .font(.system(size: 10,weight: .semibold,design: .monospaced))
                .foregroundStyle(.white.opacity(0.7))
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Button{
                withAnimation(.spring(response:0.3,dampingFraction: 0.6)) {
                    env.toggleFavorite(id: item.id)
                }
            }label:{
                Image(systemName: isFavorite ? "star.fill" : "star" )
                    .foregroundStyle(isFavorite ? Color.yellow : Color.white.opacity(0.8))
                    .scaleEffect(isFavorite ? 1.15 : 1.0)
                    .animation(.spring(response: 0.3,dampingFraction: 0.6),value:isFavorite) 
            }
        }
    }
    
    //MARK: - LoadDetail
    private func loadDetail() async{
        isLoading=true
        detail = await env.fetchDetail(for: item)
        withAnimation(.easeOut(duration: 0.3)) {
            isLoading=false
        }
    }
    
    //MARK: - LoadingView
    private var loadingView:some View{
        VStack(spacing:16){
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)
            Text("Loading...")
                .font(.system(size:14, weight:.medium))
                .foregroundStyle(.white.opacity(0.6))
        }
    }
    
    //MARK: - ContenScrollView
    private func contentScrollView(detail:PokemonDetail) -> some View{
        ScrollView(showsIndicators:false){
            VStack(spacing:0){
                heroSection(detail:detail)
                infoCard(detail:detail)
            }
        }
    }
    
    //MARK: - HeroSection
    private func heroSection(detail: PokemonDetail) -> some View{
        VStack(spacing:12){
            // Name
            Text(detail.displayName)
                .font(.system(size: 36,weight:.heavy,design:.rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.3),radius: 4,y:2)
            // Type badge
            HStack(spacing:8){
                ForEach(detail.types,id: \.slot){slot in
                    TypeBadge(typeName: slot.type.name)
                        .scaleEffect(1.15)
                        .padding(.horizontal,4)
                }
            }
            // ArtWork
            AsyncImage(url: detail.artworkURL){ phase in
                switch phase{
                case .success(let image):
                    image
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .transition(.scale(scale:0.8).combined(with:.opacity))
                case .failure:
                    Image(systemName: "questionmark.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.white.opacity(0.6))
                default:
                    ProgressView().tint(.white)
                }
            }
            .frame(width:320, height:320)
            .shadow(color: primaryColor.opacity(0.6),radius: 24,y:12)
            .padding(.vertical,8)
            
        
        }
        .padding(.top, 8)
        .padding(.bottom,20)
    }
    
    //MARK: - infoCard
    private func infoCard(detail:PokemonDetail) -> some View{
        VStack(spacing:0){
            // Pull-tab handle
            Capsule()
                .fill(Color.white.opacity(0.2))
                .frame(width:44, height:5)
                .padding(.top,14)
                .padding(.bottom,20)
            VStack(spacing:20){
                physicalStatsRow(detail:detail)
                Divider().background(Color.white.opacity(0.1))
                baseStatSection(detail:detail)
                Divider().background(Color.white.opacity(0.1))
                abilitySection(detail:detail)
            }
            .padding(.horizontal,24)
            .padding(.bottom,40)
            
        }
        .background(
            RoundedRectangle(cornerRadius: 32)
                .fill(Color(hex:"#1a1a2e").opacity(0.97))
        )
    }
    
    //MARK - Physical stats row
    private func physicalStatsRow(detail:PokemonDetail)-> some View {
        HStack{
            // Height
            physicalStatCell(
                icon:"ruler",
                title:"Height",
                value: detail.heightString,
                color:primaryColor
            )
            //Divider
            Divider()
                .frame(height:50)
                .background(Color.white.opacity(0.1))
            // Weight
            physicalStatCell(
                icon:"scalemass",
                title:"Weight",
                value: detail.weightString,
                color:primaryColor
            )
            //Experience
            if let exp=detail.baseExperience{
                //Divider
                Divider()
                    .frame(height:50)
                    .background(Color.white.opacity(0.1))
                physicalStatCell(
                    icon:"bolt",
                    title:"Base XP",
                    value: "\(exp)",
                    color:primaryColor
                )
            }
            
        }
        .frame(maxWidth:.infinity)
    }
    
    //MARK: = PhysicalStatCell
    private func physicalStatCell(icon:String, title:String,value:String,color:Color)-> some View{
        VStack(spacing:6){
            Image(systemName: icon)
                .font(.system(size: 18,weight:.semibold))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 18,weight:.bold))
                .foregroundStyle(.white)
            Text(title)
                .font(.system(size: 11,weight:.medium))
                .foregroundStyle(.white.opacity(0.45))
                .textCase(.uppercase)
        }
        .frame(maxWidth: .infinity)
    }
    //MARK: - baseStatSection
    private func baseStatSection(detail:PokemonDetail) -> some View{
        VStack(alignment:.leading, spacing:14){
            ForEach(detail.stats, id: \.stat.name){slot in
                statBar(slot:slot)
            }
        }
        .frame(maxWidth:.infinity,alignment: .leading)
        .onAppear{
            withAnimation(.spring(response:0.8, dampingFraction: 0.7).delay(0.16)){
                animateStats=true
            }
        }
    }
    
    //MARK: - StatBar
    private func statBar(slot:PokemonStatSlot) -> some View{
        let maxStat:Double=255
        let ratio=min(Double(slot.baseStat)/maxStat,1.0)
        let barColor=statColor(for: slot.baseStat)
        return HStack(spacing:12){
            Text(statDisplayName(slot.stat.name))
                .font(.system(size: 12,weight:.semibold,design:.monospaced))
                .foregroundStyle(.white)
                .frame(width:68, alignment:.leading)
            Text("\(slot.baseStat)")
                .font(.system(size: 13,weight:.bold,design:.monospaced))
                .foregroundStyle(.white)
                .frame(width:34, alignment:.trailing)
            GeometryReader{ geo in
                ZStack(alignment:.leading){
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(barColor)
                        .frame(width: animateStats ? geo.size.width * ratio : 0)
                        .animation(.spring(response:0.7, dampingFraction: 0.8).delay(0.05),value:animateStats)
                }
            }
        }
        .frame(height:8)
    }
    
    //MARK: - statColor
    private func statColor(for value:Int)-> Color{
        switch value{
        case ..<50: return Color(hex:"#F95587")  // low -> pink/red
        case ..<80: return Color(hex:"#FCD02C")  // mid ->yellow
        default: return Color(hex:"#60B33F")     //high -> green
        }
    }
    //MARK: - ststDisplayName
    private func statDisplayName(_ raw :String) -> String{
        switch raw{
        case "hp" : return "HP"
        case "attack": return "Attack"
        case "defense": return "Defense"
        case "special-attack": return "Sp. Atk"
        case "special-defense": return "sp. Def"
        default: return raw.capitalized
        }
    }
    
    //MARK: - abilitySection
    private func abilitySection(detail:PokemonDetail) -> some View{
        VStack(alignment:.leading,spacing:14){
            LazyVGrid(
                columns:[
                    GridItem(.flexible()),GridItem(.flexible())
                ],spacing:10
            ){
                ForEach(detail.abilities,id: \.ability.name){slot in
                    abilityCell(slot:slot)
                }
            }
        }
        .frame(maxWidth: .infinity,alignment:.leading)
    }
    //MARK: - abilityCell
    private func abilityCell(slot:PokemonAbilitySlot)-> some View{
        HStack(spacing:6){
            if slot.isHidden{
                Image(systemName: "eye.slash")
                    .font(.system(size:10))
                    .foregroundStyle(primaryColor)
            }
            Text(slot.ability.name.replacingOccurrences(of: "-", with: ""))
                .font(.system(size:12, weight:.semibold))
                .foregroundStyle(primaryColor.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity,alignment:.leading)
        .padding(.horizontal,12)
        .padding(.vertical,10)
        .background(
            RoundedRectangle(
                cornerRadius: 10
            )
            .fill(
                slot.isHidden
                ? Color.white.opacity((0.04))
                : primaryColor.opacity(0.18)
            )
            .overlay(
                RoundedRectangle(
                    cornerRadius: 10
                )
                .stroke(
                    
                    primaryColor.opacity(0.18)
                )
            )
        )
    }
    
}

#Preview {
    PokemonDetailView(item:PokemonListItem(name: "test", url: "https://pokeapi.co/api/v2/pokemon/1"))
        .environment(AppEnvironment())
}
