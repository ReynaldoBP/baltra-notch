import SwiftUI

/// La isla abierta: pestañas arriba y el contenido de la elegida.
struct Panel: View {
    @ObservedObject var estado: Estado
    @ObservedObject var bateria: Bateria
    @ObservedObject var tiempo: Temporizador
    @ObservedObject var bandeja: Bandeja
    let musica: Musica
    let calendario: Calendario
    let recibiendo: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 2) {
                ForEach(Pestana.izquierda, id: \.self) { boton($0) }
                Spacer()
                ForEach(Pestana.derecha, id: \.self) { boton($0) }
                if !Estado.enCaptura {
                    Menu {
                        Toggle(tr("Mostrar siempre", "Always show"), isOn: $estado.siempre)
                        Toggle(tr("Abrir al encender la Mac", "Open at login"), isOn: Binding(get: { InicioAutomatico.activo }, set: { InicioAutomatico.cambiar($0); estado.objectWillChange.send() }))
                        Text(tr("Abrir o cerrar: ⌃⌥I", "Open or close: ⌃⌥I"))
                        Divider()
                        Button(tr("Salir de Baltra Notch", "Quit Baltra Notch")) { NSApp.terminate(nil) }
                    } label: {
                        Image(systemName: "ellipsis").frame(width: 28, height: 24).contentShape(Rectangle())
                    }
                    .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                    .accessibilityLabel(tr("Opciones", "Options"))
                }
            }
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, -8)
            .frame(height: estado.notch.height)

            Group {
                switch estado.pestana {
                case .inicio: InicioVista(bateria: bateria)
                case .musica: MusicaVista(musica: musica)
                case .tiempo: TiempoVista(tiempo: tiempo)
                case .calendario: CalendarioVista(calendario: calendario)
                case .bandeja: BandejaVista(estado: estado, bandeja: bandeja, recibiendo: recibiendo)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 24).padding(.bottom, 14)
        .foregroundStyle(.white)
    }

    private func boton(_ p: Pestana) -> some View {
        Button { estado.pestana = p } label: {
            Image(systemName: p.icono)
                .foregroundStyle(.white.opacity(estado.pestana == p ? 1 : 0.4))
                .frame(width: 31, height: 24)
                .background { if estado.pestana == p { Capsule().fill(.white.opacity(0.16)) } }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain).help(p.nombre).accessibilityLabel(p.nombre)
    }
}
