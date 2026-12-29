import SwiftUI

struct MusicaVista: View {
    @ObservedObject var musica: Musica

    var body: some View {
        if let c = musica.cancion {
            HStack(spacing: 18) {
                Caratula(imagen: musica.caratula, lado: 112)
                VStack(alignment: .leading, spacing: 0) {
                    Text(c.titulo).font(.system(size: 16, weight: .semibold)).lineLimit(1)
                    Text(c.artista.isEmpty ? c.reproductor : c.artista)
                        .font(.system(size: 13)).foregroundStyle(.white.opacity(0.65)).lineLimit(1).padding(.top, 2)
                    Spacer(minLength: 4)
                    avance(c)
                    Spacer(minLength: 4)
                    HStack(spacing: 26) {
                        if c.tieneAnterior { control("backward.fill", 17, tr("Anterior", "Previous")) { musica.anterior() } }
                        control(musica.sonando ? "pause.fill" : "play.fill", 24, musica.sonando ? tr("Pausar", "Pause") : tr("Reproducir", "Play")) { musica.alternar() }
                        if c.tieneSiguiente { control("forward.fill", 17, tr("Siguiente", "Next")) { musica.siguiente() } }
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(height: 112)
            }
        } else {
            VStack(spacing: 6) {
                Text(tr("No hay nada sonando", "Nothing playing")).font(.system(size: 13, weight: .semibold))
                Text(tr("Pon algo en YouTube Music, Música, Spotify…", "Play something on YouTube Music, Music, Spotify…")).font(.system(size: 12)).foregroundStyle(.white.opacity(0.6))
            }
        }
    }

    @ViewBuilder private func avance(_ c: Cancion) -> some View {
        if c.duracion > 0 {
            // Solo avanza cada segundo si está sonando.
            TimelineView(.periodic(from: musica.posicion.fecha, by: musica.sonando ? 1 : 3600)) { t in
                let s = musica.arrastre ?? musica.transcurrido(en: musica.sonando ? t.date : Date())
                VStack(spacing: 0) {
                    GeometryReader { g in
                        let x = g.size.width * s / c.duracion
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.18)).frame(height: 4)
                            Capsule().fill(.white).frame(width: x, height: 4)
                            if c.sePuedeAdelantar {
                                let d: CGFloat = musica.arrastre == nil ? 10 : 14
                                Circle().fill(.white).frame(width: d, height: d).offset(x: min(max(0, x - d / 2), g.size.width - d))
                            }
                        }
                        .frame(maxHeight: .infinity)
                    }
                    .frame(height: 16)
                    HStack {
                        Text(Self.minutos(s)); Spacer(); Text(Self.minutos(c.duracion))
                    }
                    .font(.system(size: 10, weight: .medium)).monospacedDigit().foregroundStyle(.white.opacity(0.55))
                }
            }
            // La zona que se puede tocar es más alta que la línea, para acertar fácil.
            .overlay(alignment: .top) {
                if c.sePuedeAdelantar {
                    GeometryReader { g in
                        Color.clear.contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0)
                                .onChanged { musica.arrastre = c.duracion * min(max(0, $0.location.x / g.size.width), 1) }
                                .onEnded { _ in musica.soltarBarra() })
                    }
                    .frame(height: 20)
                }
            }
        }
    }

    static func minutos(_ s: TimeInterval) -> String { String(format: "%d:%02d", Int(s) / 60, Int(s) % 60) }

    private func control(_ icono: String, _ t: CGFloat, _ nombre: String, _ accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: icono).font(.system(size: t)).frame(width: 40, height: 32).contentShape(Rectangle())
        }
        .buttonStyle(.plain).help(nombre).accessibilityLabel(nombre)
    }
}
