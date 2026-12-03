import SwiftUI

struct Card: Codable, Identifiable {
    var id = UUID()
    let name: String
    let rank: String
    let effect: String
    var value: Int {
        let base = ["E": 5,"D": 12,"C": 30,"B": 80,"A": 200,"S": 700,"SS": 5000][rank] ?? 5
        return base * (["Normal":1,"Foil":2,"Metalizado":3,"Holográfico":5,"Full Art":8][effect] ?? 1)
    }
}
struct Save: Codable {
    var coins = 100
    var starter = true
    var cards: [Card] = []
    var pending: [Card] = []
}
@main struct CardCollectorApp: App {
    var body: some Scene { WindowGroup { CollectorView().preferredColorScheme(.dark) } }
}
struct CollectorView: View {
    @AppStorage("collector.save.v1") private var stored = ""
    @State private var save = Save()
    @State private var tab = 0
    @State private var loaded = false
    @State private var message = ""
    private let names = [
        ["Viajante","Guardião","Sentinela","Mercador","Ferreiro","Arqueiro","Escudeiro","Patrulheiro","Peregrino","Caçador"],
        ["Cavaleiro Cinzento","Acólito","Alquimista","Batedor","Espadachim","Monge","Curandeiro","Corvo","Arauto","Vigia"],
        ["Guardião das Cinzas","Bruxa da Névoa","Cavaleiro da Lua","Lobo da Cripta","Mago Errante","Gigante de Pedra","Sombra Antiga","Capitão da Torre"],
        ["Dragão Pálido","Duelista Sombrio","Oráculo","Cavaleiro de Bronze","Vigia Abissal","Revenante","Mestre das Chamas","Rainha da Névoa"],
        ["Rei de Ferro","Cavaleiro Solar","Devorador de Almas","Senhora do Eclipse","Dragão Ancestral","Paladino Caído","Guardião do Trono"],
        ["Soberano das Cinzas","Imperatriz do Vazio","Dragão Celestial","Cavaleiro Eterno","Senhor da Tempestade","Deus Esquecido"],
        ["Soberano Sem Coroa"]
    ]
    private let ranks = ["E","D","C","B","A","S","SS"]
    private func persist() {
        if let data = try? JSONEncoder().encode(save), let string = String(data:data,encoding:.utf8) { stored = string }
    }
    private func draw(premium: Bool) -> Card {
        let weights = premium ? [2800,3500,2000,1000,500,190,10] : [5000,4000,700,200,80,19,1]
        var roll = Int.random(in:0..<10000)
        var index = 0
        for (i,w) in weights.enumerated() { if roll < w { index = i; break }; roll -= w }
        let e = Int.random(in:0..<10000)
        let effect = e < 5 ? "Full Art" : e < 25 ? "Holográfico" : e < 100 ? "Metalizado" : e < 500 ? "Foil" : "Normal"
        return Card(name:names[index].randomElement() ?? "Viajante",rank:ranks[index],effect:effect)
    }
    private func buy(_ count: Int, premium: Bool, free: Bool = false) {
        guard loaded, save.pending.isEmpty else { return }
        let price = free ? 0 : (premium ? 200 : 50) * count * (count == 10 ? 9 : 10) / 10
        guard save.coins >= price, !free || save.starter else { message = "Saldo insuficiente."; return }
        save.coins -= price
        if free { save.starter = false }
        save.pending = (0..<(count*5)).map { _ in draw(premium:premium) }
        message = ""; persist()
    }
    private func resolve(_ card: Card, sell: Bool) {
        guard save.pending.first?.id == card.id else { return }
        if sell { save.coins += card.value } else { save.cards.append(card) }
        save.pending.removeFirst(); persist()
    }
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("CARD COLLECTOR").font(.headline).foregroundStyle(.yellow)
                Spacer()
                Label("\(save.coins)",systemImage:"circle.hexagongrid.fill").foregroundStyle(.yellow)
            }
            .padding(.horizontal)
            Picker("Seção",selection:$tab) { Text("Loja").tag(0); Text("Álbum").tag(1) }.pickerStyle(.segmented).padding(.horizontal)
            ScrollView {
                if let card = save.pending.first {
                    VStack(spacing:14) {
                        Text("Cartas restantes: \(save.pending.count)")
                        cardView(card)
                        Text(save.cards.contains(where:{$0.name == card.name && $0.effect == card.effect}) ? "Duplicada" : "Nova na coleção")
                        HStack {
                            Button("Vender +\(card.value)") { resolve(card,sell:true) }.buttonStyle(.bordered)
                            Button("Guardar") { resolve(card,sell:false) }.buttonStyle(.borderedProminent)
                        }
                    }.padding()
                } else if tab == 0 {
                    VStack(spacing:12) {
                        Text("Coleção de teste • Reino das Cinzas").font(.title2)
                        Text("50 cartas • 5 por pacote").foregroundStyle(.secondary)
                        if save.starter { Button("Abrir pacote inicial grátis") { buy(1,premium:false,free:true) }.buttonStyle(.borderedProminent) }
                        Button("Pacote comum — 50") { buy(1,premium:false) }.buttonStyle(.bordered)
                        Button("Caixa comum (10) — 450") { buy(10,premium:false) }.buttonStyle(.bordered)
                        Button("Pacote premium — 200") { buy(1,premium:true) }.buttonStyle(.bordered)
                        Button("Caixa premium (10) — 1.800") { buy(10,premium:true) }.buttonStyle(.bordered)
                        Text("Chance SS: comum 0,01%; premium 0,10%. Efeitos sorteados separadamente.").font(.footnote)
                        Text(message).foregroundStyle(.orange)
                    }.padding()
                } else {
                    VStack(spacing:12) {
                        Text("Álbum: \(Set(save.cards.map{$0.name}).count)/50 • \(save.cards.count) cartas")
                        ForEach(save.cards) { card in
                            HStack {
                                VStack(alignment:.leading) { Text(card.name).bold(); Text("\(card.rank) • \(card.effect)").font(.caption) }
                                Spacer()
                                Button("Vender \(card.value)") {
                                    if let i = save.cards.firstIndex(where:{$0.id == card.id}) { save.coins += save.cards[i].value; save.cards.remove(at:i); persist() }
                                }.buttonStyle(.bordered)
                            }.padding(8)
                        }
                    }.padding()
                }
            }
        }
        .padding(.top)
        .background(Color(red:0.10,green:0.07,blue:0.15).ignoresSafeArea())
        .onAppear {
            guard !loaded else { return }
            if let data = stored.data(using:.utf8), let decoded = try? JSONDecoder().decode(Save.self,from:data) { save = decoded }
            loaded = true
        }
    }
    private func cardView(_ card: Card) -> some View {
        VStack(spacing:12) {
            Text(card.rank).font(.largeTitle.bold())
            Image(systemName:"sparkles").font(.system(size:52))
            Text(card.name).font(.title2.bold())
            Text(card.effect)
            Text("Valor: \(card.value)")
        }.padding(24).frame(maxWidth:320).background(.purple.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(.yellow,lineWidth:2))
    }
}
