import AppKit
import SwiftUI

struct BandejaVista: View {
    let estado: Estado
    @ObservedObject var bandeja: Bandeja
    let recibiendo: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(recibiendo ? Color.orange : .white.opacity(0.2), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                    .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(recibiendo ? 0.12 : 0.04)))
                if bandeja.archivos.isEmpty {
                    Label(recibiendo ? tr("Suéltalo aquí", "Drop it here") : tr("Arrastra archivos hasta el notch", "Drag files to the notch"), systemImage: "tray.and.arrow.down")
                        .font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.6))
                } else if Estado.enCaptura {
                    fila
                } else {
                    ScrollView(.horizontal) { fila }.scrollIndicators(.never)
                }
            }
            if !bandeja.archivos.isEmpty {
                HStack {
                    Text(bandeja.archivos.count == 1 ? tr("1 archivo", "1 file") : tr("\(bandeja.archivos.count) archivos", "\(bandeja.archivos.count) files"))
                        .font(.system(size: 12)).foregroundStyle(.white.opacity(0.6))
                    Spacer()
                    Button(tr("Vaciar", "Clear")) { bandeja.vaciar() }.buttonStyle(Pastilla())
                        .help(tr("Los quita de la bandeja; los archivos no se borran", "Removes them from the tray; files are not deleted"))
                }
            }
        }
    }

    private var fila: some View {
        HStack(spacing: 4) { ForEach(bandeja.archivos, id: \.self) { Ficha(url: $0, estado: estado, bandeja: bandeja) } }
            .padding(.horizontal, 8)
    }
}

struct Ficha: View {
    let url: URL
    @ObservedObject var estado: Estado
    let bandeja: Bandeja
    private var encima: Bool { estado.senalado == url }

    var body: some View {
        VStack(spacing: 3) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable().frame(width: 40, height: 40)
            Text(url.lastPathComponent).font(.system(size: 10)).lineLimit(1).truncationMode(.middle)
        }
        .frame(width: 76, height: 66)
        .background(RoundedRectangle(cornerRadius: 10).fill(.white.opacity(encima ? 0.12 : 0)))
        .overlay { if !Estado.enCaptura { Arrastrable(url: url, estado: estado) } }
        .overlay(alignment: .topTrailing) {
            if encima {
                Button { bandeja.quitar(url) } label: {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 15)).symbolRenderingMode(.palette)
                        .foregroundStyle(.black, .white)
                }
                .buttonStyle(.plain).padding(2).accessibilityLabel(tr("Quitar de la bandeja", "Remove from tray"))
            }
        }
        .onHover { if $0 { estado.senalado = url } else if encima { estado.senalado = nil } }
        .help(url.lastPathComponent)
    }
}

/// Capa invisible sobre cada archivo: permite arrastrarlo hacia otra app y abrirlo con doble clic.
struct Arrastrable: NSViewRepresentable {
    let url: URL
    let estado: Estado

    func makeNSView(context: Context) -> Vista { Vista() }
    func updateNSView(_ v: Vista, context: Context) { v.url = url; v.estado = estado }

    final class Vista: NSView, NSDraggingSource {
        var url: URL?
        weak var estado: Estado?
        private var inicio: NSPoint?

        override func acceptsFirstMouse(for _: NSEvent?) -> Bool { true }
        override func mouseDown(with e: NSEvent) { inicio = e.locationInWindow }
        override func mouseUp(with e: NSEvent) {
            if e.clickCount == 2, let url { NSWorkspace.shared.open(url) }
        }
        override func mouseDragged(with e: NSEvent) {
            guard let url, let i = inicio, hypot(e.locationInWindow.x - i.x, e.locationInWindow.y - i.y) > 4 else { return }
            inicio = nil
            let item = NSDraggingItem(pasteboardWriter: url as NSURL)
            let p = convert(e.locationInWindow, from: nil)
            item.setDraggingFrame(NSRect(x: p.x - 24, y: p.y - 24, width: 48, height: 48),
                                  contents: NSWorkspace.shared.icon(forFile: url.path))
            estado?.arrastrando = true
            beginDraggingSession(with: [item], event: e, source: self)
        }
        // Hacia afuera siempre es copia, para que el original no se mueva de su carpeta.
        func draggingSession(_: NSDraggingSession, sourceOperationMaskFor c: NSDraggingContext) -> NSDragOperation {
            c == .outsideApplication ? .copy : []
        }
        func draggingSession(_: NSDraggingSession, endedAt _: NSPoint, operation _: NSDragOperation) {
            estado?.arrastrando = false
        }
    }
}
