import AppKit
import SwiftUI

struct CalendarioVista: View {
    @ObservedObject var calendario: Calendario
    private let ancho: CGFloat = 32

    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            mes.frame(width: ancho * 7)
            Rectangle().fill(.white.opacity(0.12)).frame(width: 1)
            agenda.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var mes: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Button { calendario.irAHoy() } label: {
                    Text(Fechas.texto(calendario.mes, "MMMM yyyy")).font(.system(size: 14, weight: .semibold)).contentShape(Rectangle())
                }
                .buttonStyle(.plain).padding(.leading, 9).help(tr("Volver a hoy", "Back to today"))
                Spacer()
                flecha("chevron.left", tr("Mes anterior", "Previous month"), -1)
                flecha("chevron.right", tr("Mes siguiente", "Next month"), 1)
            }
            .frame(height: 24)
            HStack(spacing: 0) {
                ForEach(Array(Fechas.iniciales.enumerated()), id: \.offset) { _, l in
                    Text(l).font(.system(size: 10, weight: .semibold)).foregroundStyle(.white.opacity(0.45)).frame(width: ancho, height: 16)
                }
            }
            let dias = calendario.dias
            ForEach(0..<6, id: \.self) { s in
                HStack(spacing: 0) { ForEach(0..<7, id: \.self) { d in celda(dias[s * 7 + d]) } }
            }
        }
    }

    private func flecha(_ icono: String, _ nombre: String, _ n: Int) -> some View {
        Button { calendario.mover(meses: n) } label: {
            Image(systemName: icono).font(.system(size: 11, weight: .bold)).frame(width: 26, height: 24).contentShape(Rectangle())
        }
        .buttonStyle(.plain).help(nombre).accessibilityLabel(nombre)
    }

    private func celda(_ d: Date) -> some View {
        let cal = Fechas.calendario
        let hoy = cal.isDateInToday(d), elegido = cal.isDate(d, inSameDayAs: calendario.dia)
        let delMes = cal.isDate(d, equalTo: calendario.mes, toGranularity: .month)
        return Button { calendario.elegir(d) } label: {
            Text("\(cal.component(.day, from: d))")
                .font(.system(size: 12, weight: hoy || elegido ? .bold : .medium)).monospacedDigit()
                .foregroundStyle(elegido && !hoy ? .black : .white.opacity(delMes || hoy ? 1 : 0.3))
                .frame(width: 26, height: 20)
                .background { if hoy { Capsule().fill(.red) } else if elegido { Capsule().fill(.white) } }
                .overlay { if hoy && elegido { Capsule().strokeBorder(.white, lineWidth: 1.5) } }
                .overlay(alignment: .bottom) {
                    if calendario.eventos[d]?.isEmpty == false {
                        Circle().fill(elegido && !hoy ? .black : .white.opacity(delMes ? 0.9 : 0.3)).frame(width: 3, height: 3).offset(y: -1)
                    }
                }
                .frame(width: ancho, height: 22).contentShape(Rectangle())
        }
        .buttonStyle(.plain).accessibilityLabel(Fechas.largo(d))
    }

    private var agenda: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Fechas.largo(calendario.dia)).font(.system(size: 13, weight: .semibold)).frame(height: 24)
            switch calendario.permiso {
            case .sinPedir:
                nota(tr("Baltra Notch puede mostrar aquí tus eventos. Solo los lee.", "Baltra Notch can show your events here. It only reads them."))
                Button(tr("Mostrar mis eventos", "Show my events")) { calendario.pedirPermiso() }.buttonStyle(Pastilla())
            case .negado:
                nota(tr("Falta el permiso para ver tus eventos.", "Permission is needed to show your events."))
                Button(tr("Abrir ajustes", "Open Settings")) {
                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")!)
                }
                .buttonStyle(Pastilla())
            case .concedido:
                let lista = calendario.eventos[calendario.dia] ?? []
                if lista.isEmpty { nota(tr("Sin eventos este día.", "No events this day.")) }
                else if Estado.enCaptura { filas(lista) }
                else { ScrollView { filas(lista) }.scrollIndicators(.never) }
            }
        }
    }

    private func nota(_ t: String) -> some View {
        Text(t).font(.system(size: 12)).foregroundStyle(.white.opacity(0.6)).fixedSize(horizontal: false, vertical: true)
    }

    private func filas(_ lista: [Evento]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(lista) { e in
                HStack(spacing: 8) {
                    Capsule().fill(e.color).frame(width: 3, height: 28)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(e.titulo).font(.system(size: 12, weight: .semibold)).lineLimit(1)
                        Text(e.todoElDia ? tr("Todo el día", "All day") : "\(Fechas.texto(e.inicio, "HH:mm")) – \(Fechas.texto(e.fin, "HH:mm"))")
                            .font(.system(size: 11)).monospacedDigit().foregroundStyle(.white.opacity(0.6))
                    }
                }
                .help(e.titulo)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
