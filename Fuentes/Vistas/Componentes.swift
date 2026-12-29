import SwiftUI

/// Botón redondeado común a todas las pestañas.
struct Pastilla: ButtonStyle {
    var principal = false
    var elegida = false
    func makeBody(configuration c: Configuration) -> some View {
        c.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(principal ? .black : .white)
            .padding(.horizontal, 12).frame(height: 28)
            .background(Capsule().fill(principal ? Color.orange : .white.opacity(elegida ? 0.3 : 0.12)))
            .opacity(c.isPressed ? 0.6 : 1)
            .contentShape(Capsule())
    }
}

struct Caratula: View {
    let imagen: NSImage?
    let lado: CGFloat
    var body: some View {
        ZStack {
            if let imagen {
                Image(nsImage: imagen).resizable().scaledToFill()
            } else {
                LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: "music.note").font(.system(size: lado * 0.42, weight: .semibold)).foregroundStyle(.white.opacity(0.9))
            }
        }
        .frame(width: lado, height: lado)
        .clipShape(RoundedRectangle(cornerRadius: lado * 0.2))
    }
}

extension Bateria {
    var color: Color {
        if enchufada { return .green }
        return nivel <= 10 ? .red : nivel <= 20 ? .orange : .white
    }
}
