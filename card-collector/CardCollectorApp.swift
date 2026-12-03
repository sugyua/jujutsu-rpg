import SwiftUI

@main
struct CardCollectorApp: App {
    var body: some Scene {
        WindowGroup { WelcomeView().preferredColorScheme(.dark) }
    }
}

struct WelcomeView: View {
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 18) {
                    Image(systemName: "rectangle.on.rectangle.angled")
                        .font(.system(size: 64, weight: .light))
                        .foregroundStyle(.yellow)
                        .padding(.bottom, 6)
                    Text("CARD COLLECTOR")
                        .font(.system(size: 32, weight: .bold, design: .serif))
                        .foregroundStyle(Color(red: 0.94, green: 0.79, blue: 0.46))
                    Text("Versão 0.0.1")
                        .font(.headline)
                    Label("Aplicativo iniciado com sucesso", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("Teste de instalação • Sugyua Store")
                        .foregroundStyle(.secondary)
                    Text("Modo " + (geometry.size.width > geometry.size.height ? "horizontal" : "vertical"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Protótipo offline. A loja, os álbuns e os pacotes ainda não estão disponíveis.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                .multilineTextAlignment(.center)
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
            .background(
                LinearGradient(colors: [Color(red: 0.13, green: 0.10, blue: 0.18), .black], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            )
        }
    }
}
