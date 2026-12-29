import SwiftUI

struct TiempoVista: View {
    @ObservedObject var tiempo: Temporizador

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Segundero(tiempo: tiempo) { ahora in
                    Text(tiempo.modo == .terminado ? tr("¡Tiempo!", "Time's up!") : Temporizador.texto(tiempo.restante(en: ahora)))
                        .font(.system(size: 46, weight: .semibold, design: .rounded)).monospacedDigit()
                        .foregroundStyle(tiempo.modo == .listo ? .white : .orange)
                }
                Spacer()
                acciones
            }
            if tiempo.enCurso {
                Segundero(tiempo: tiempo) { ahora in
                    GeometryReader { g in
                        Capsule().fill(.white.opacity(0.15))
                        Capsule().fill(.orange).frame(width: g.size.width * min(1, tiempo.restante(en: ahora) / tiempo.total))
                    }
                    .frame(height: 6)
                }
                .frame(height: 28)
            } else if tiempo.modo == .listo {
                HStack(spacing: 8) {
                    ForEach([5, 10, 15, 25, 45, 60], id: \.self) { m in
                        Button { tiempo.elegir(minutos: m) } label: { Text("\(m) min").fixedSize().frame(maxWidth: .infinity) }
                            .buttonStyle(Pastilla(elegida: Int(tiempo.duracion) == m * 60))
                    }
                }
            }
        }
    }

    @ViewBuilder private var acciones: some View {
        HStack(spacing: 8) {
            switch tiempo.modo {
            case .listo:
                Button { tiempo.elegir(minutos: Int(tiempo.duracion) / 60 - 1) } label: { Image(systemName: "minus") }
                    .buttonStyle(Pastilla()).accessibilityLabel(tr("Un minuto menos", "One minute less"))
                Button { tiempo.elegir(minutos: Int(tiempo.duracion) / 60 + 1) } label: { Image(systemName: "plus") }
                    .buttonStyle(Pastilla()).accessibilityLabel(tr("Un minuto más", "One minute more"))
                Button(tr("Iniciar", "Start")) { tiempo.iniciar() }.buttonStyle(Pastilla(principal: true))
            case .corriendo, .pausado:
                Button("+1 min") { tiempo.sumarMinuto() }.buttonStyle(Pastilla())
                Button(tr("Cancelar", "Cancel")) { tiempo.detener() }.buttonStyle(Pastilla())
                Button(tiempo.pausado ? tr("Seguir", "Resume") : tr("Pausar", "Pause")) { tiempo.alternarPausa() }.buttonStyle(Pastilla(principal: true))
            case .terminado:
                Button(tr("Repetir", "Repeat")) { tiempo.iniciar() }.buttonStyle(Pastilla())
                Button(tr("Listo", "Done")) { tiempo.detener() }.buttonStyle(Pastilla(principal: true))
            }
        }
    }
}

/// Redibuja una vez por segundo, justo cuando cambia el número. En pausa no gasta nada.
struct Segundero<C: View>: View {
    @ObservedObject var tiempo: Temporizador
    @ViewBuilder var contenido: (Date) -> C
    var body: some View {
        if case .corriendo(let fin) = tiempo.modo {
            TimelineView(.periodic(from: fin.addingTimeInterval(-tiempo.restante().rounded(.up)), by: 1)) { contenido($0.date) }
        } else {
            contenido(Date())
        }
    }
}
