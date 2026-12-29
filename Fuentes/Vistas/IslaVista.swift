import SwiftUI

/// La isla completa: dibuja la silueta y elige qué mostrar según el estado.
struct IslaVista: View {
    @ObservedObject var estado: Estado
    @ObservedObject var bateria: Bateria
    @ObservedObject var tiempo: Temporizador
    @ObservedObject var bandeja: Bandeja
    @ObservedObject var musica: Musica
    @ObservedObject var calendario: Calendario
    @Environment(\.accessibilityReduceMotion) private var sinMovimiento

    var body: some View {
        let t = estado.tamano
        let abierta = estado.fase == .abierta
        ZStack(alignment: .top) {
            Silueta(arriba: abierta ? 14 : 6, abajo: abierta ? 30 : t.height > estado.notch.height ? 24 : 11)
                .fill(.black)
                .shadow(color: .black.opacity(abierta ? 0.45 : 0), radius: 16, y: 6)
            if estado.fase == .aviso { aviso.transition(.opacity) }
            if estado.fase == .reposo {
                switch estado.reposo {
                case .contador: contador.transition(.opacity)
                case .evento:
                    if let e = calendario.proximo {
                        TimelineView(.everyMinute) { lados("calendar", Calendario.falta(e, en: $0.date), e.color) }.transition(.opacity)
                    }
                case .musica: sonando.transition(.opacity)
                case .datos: datos.transition(.opacity)
                case .nada: EmptyView()
                }
            }
            if abierta {
                Panel(estado: estado, bateria: bateria, tiempo: tiempo, bandeja: bandeja, musica: musica, calendario: calendario, recibiendo: estado.recibiendo)
                    .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .top)))
            }
        }
        .frame(width: t.width, height: t.height)
        .contentShape(Rectangle())
        .modifier(RecibeArchivos(estado: estado, bandeja: bandeja))
        .animation(sinMovimiento ? .easeOut(duration: 0.15) : .spring(response: 0.38, dampingFraction: 0.78), value: estado.fase)
        .animation(sinMovimiento ? .easeOut(duration: 0.15) : .spring(response: 0.42, dampingFraction: 0.8), value: t)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .environment(\.colorScheme, .dark)
    }

    /// Aviso breve a los lados del notch.
    @ViewBuilder private var aviso: some View {
        switch estado.aviso {
        case .cargador:
            lados(bateria.enchufada ? "bolt.fill" : "powerplug", "\(bateria.nivel) %", bateria.color)
        case .bateriaBaja:
            lados("battery.25percent", "\(bateria.nivel) %", bateria.color)
        case .evento:
            if let a = calendario.avisado { evento(a.evento, otros: a.otros) }
        case .cancion:
            if let c = musica.cancion { cancion(c) }
        case .tiempo:
            lados("bell.fill", tr("¡Tiempo!", "Time's up!"), .orange)
        }
    }

    /// Crece unos segundos al cambiar de canción.
    private func cancion(_ c: Cancion) -> some View {
        HStack(spacing: 12) {
            Caratula(imagen: musica.caratula, lado: 42)
            VStack(alignment: .leading, spacing: 1) {
                Text(c.titulo).font(.system(size: 13, weight: .semibold))
                Text(c.artista.isEmpty ? c.reproductor : c.artista).font(.system(size: 12)).foregroundStyle(.white.opacity(0.65))
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            Image(systemName: "waveform").font(.system(size: 15, weight: .semibold)).foregroundStyle(.pink)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .frame(height: 50)
        .padding(.top, estado.notch.height)
    }

    private func evento(_ e: Evento, otros: Int) -> some View {
        HStack(spacing: 12) {
            Capsule().fill(e.color).frame(width: 4, height: 36)
            VStack(alignment: .leading, spacing: 1) {
                Text(otros > 0 ? tr("\(e.titulo) y \(otros) más", "\(e.titulo) and \(otros) more") : e.titulo).font(.system(size: 13, weight: .semibold))
                Text(e.inicio > Date() ? tr("En", "In") + " \(Calendario.falta(e)) · \(Fechas.texto(e.inicio, "HH:mm"))" : tr("Empieza ahora", "Starting now"))
                    .font(.system(size: 12)).monospacedDigit().foregroundStyle(.white.opacity(0.65))
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            Image(systemName: "calendar").font(.system(size: 17, weight: .semibold)).foregroundStyle(e.color)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .frame(height: 50)
        .padding(.top, estado.notch.height)
    }

    /// Cuando no pasa nada: el día y la batería.
    private var datos: some View {
        TimelineView(.everyMinute) { reloj in
            HStack {
                Text(Fechas.texto(reloj.date, "EEE d").replacingOccurrences(of: ".", with: ""))
                Spacer()
                HStack(spacing: 3) {
                    if bateria.enchufada { Image(systemName: "bolt.fill").font(.system(size: 10)) }
                    Text("\(bateria.nivel) %").monospacedDigit()
                }
                .foregroundStyle(bateria.color)
            }
            .font(.system(size: 12, weight: .semibold))
            .lineLimit(1).minimumScaleFactor(0.8)
            .foregroundStyle(.white)
            .padding(.horizontal, 9)
            .frame(height: estado.notch.height)
        }
    }

    private var sonando: some View {
        HStack {
            Caratula(imagen: musica.caratula, lado: 24)
            Spacer()
            Image(systemName: "waveform").font(.system(size: 14, weight: .semibold)).foregroundStyle(.pink)
        }
        .padding(.horizontal, 10)
        .frame(height: estado.notch.height)
    }

    private var contador: some View {
        Segundero(tiempo: tiempo) { ahora in
            lados(tiempo.pausado ? "pause.fill" : "timer", Temporizador.texto(tiempo.restante(en: ahora)), .orange)
        }
    }

    private func lados(_ icono: String, _ texto: String, _ color: Color) -> some View {
        HStack {
            Image(systemName: icono)
            Spacer()
            Text(texto).monospacedDigit()
        }
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(color)
        .padding(.horizontal, 14)
        .frame(height: estado.notch.height)
    }
}

/// Soltar archivos sobre la isla. Se omite al capturar imágenes: ahí se dibujaría como un recuadro amarillo.
private struct RecibeArchivos: ViewModifier {
    let estado: Estado
    let bandeja: Bandeja

    func body(content: Content) -> some View {
        if Estado.enCaptura {
            content
        } else {
            content.dropDestination(for: URL.self) { urls, _ in
                bandeja.agregar(urls)
                estado.pestana = .bandeja
                return true
            } isTargeted: { estado.recibiendo = $0 }
        }
    }
}
