import AppKit
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

/// Solo para desarrollo: guarda una imagen de cada estado de la isla, con datos inventados.
enum Captura {
    @MainActor static func guardar(en carpeta: URL) {
        let d = Datos()
        let (bateria, archivos, corriendo, musica, video, callada, agenda) = (d.bateria, d.archivos, d.corriendo, d.musica, d.video, d.callada, d.agenda)
        let casos: [(String, Fase, Pestana, Temporizador, Bandeja)] = [
            ("contador", .reposo, .inicio, corriendo, Bandeja()),
            ("inicio", .abierta, .inicio, Temporizador(), Bandeja()),
            ("tiempo", .abierta, .tiempo, Temporizador(), Bandeja()),
            ("tiempo-corriendo", .abierta, .tiempo, corriendo, Bandeja()),
            ("bandeja-vacia", .abierta, .bandeja, Temporizador(), Bandeja()),
            ("bandeja", .abierta, .bandeja, Temporizador(), archivos),
        ]
        for (nombre, fase, pestana, tiempo, bandeja, musica) in casos.map({ ($0.0, $0.1, $0.2, $0.3, $0.4, callada) }) + [
            ("musica-reposo", .reposo, .inicio, Temporizador(), Bandeja(), musica),
            ("datos", .reposo, .inicio, Temporizador(), Bandeja(), callada),
            ("cancion", .aviso, .inicio, Temporizador(), Bandeja(), musica),
            ("calendario", .abierta, .calendario, Temporizador(), Bandeja(), callada),
            ("calendario-permiso", .abierta, .calendario, Temporizador(), Bandeja(), callada),
            ("evento", .aviso, .inicio, Temporizador(), Bandeja(), callada),
            ("evento-reposo", .reposo, .inicio, Temporizador(), Bandeja(), callada),
            ("musica", .abierta, .musica, Temporizador(), Bandeja(), musica),
            ("video", .abierta, .musica, Temporizador(), Bandeja(), video),
            ("musica-vacia", .abierta, .musica, Temporizador(), Bandeja(), callada),
        ] {
            let e = Estado()
            e.fase = fase
            e.aviso = nombre == "evento" ? .evento : .cancion
            e.conEvento = nombre == "evento-reposo"
            e.pestana = pestana
            e.conContador = tiempo.enCurso
            e.conMusica = musica.sonando
            let r = ImageRenderer(content: IslaVista(estado: e, bateria: bateria, tiempo: tiempo, bandeja: bandeja, musica: musica, calendario: nombre == "calendario-permiso" ? Calendario() : agenda)
                .frame(width: Estado.ventana.width, height: Estado.ventana.height)
                .background(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)))
            r.scale = 2
            if let img = r.cgImage, let png = NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:]) {
                try? png.write(to: carpeta.appendingPathComponent(nombre + ".png"))
            }
        }
    }

    /// La isla abriéndose, recorriendo sus pestañas y cerrándose.
    @MainActor static func animacion(en archivo: URL) {
        let d = Datos()
        let e = Estado()
        var cuadros: [(CGImage, Double)] = []
        func cuadro(_ segundos: Double, tiempo: Temporizador = Temporizador(), bandeja: Bandeja = Bandeja(), musica: Musica? = nil) {
            let r = ImageRenderer(content: IslaVista(estado: e, bateria: d.bateria, tiempo: tiempo, bandeja: bandeja, musica: musica ?? d.callada, calendario: d.agenda)
                .frame(width: Estado.ventana.width, height: Estado.ventana.height)
                .background(LinearGradient(colors: [Color(red: 0.16, green: 0.12, blue: 0.36), Color(red: 0.55, green: 0.25, blue: 0.55)], startPoint: .top, endPoint: .bottom)))
            r.scale = 1.5
            if let img = r.cgImage { cuadros.append((img, segundos)) }
        }
        /// Silueta vacía que pasa de un tamaño a otro.
        func crecer(de a: CGSize, a b: CGSize) {
            e.fase = .reposo; e.siempre = false
            for i in 1...5 {
                let x = Double(i) / 6, t = 1 - (1 - x) * (1 - x)
                e.tamanoForzado = CGSize(width: a.width + (b.width - a.width) * t, height: a.height + (b.height - a.height) * t)
                cuadro(0.05)
            }
            e.tamanoForzado = nil
        }
        func abierta(_ p: Pestana) -> CGSize { e.fase = .abierta; e.pestana = p; return e.tamano }
        func reposo(_ conMusica: Bool) -> CGSize { e.fase = .reposo; e.siempre = true; e.conMusica = conMusica; return e.tamano }

        // El valor guardado de «Mostrar siempre» se respeta: aquí se cambia y al final se repone.
        let antes = e.siempre
        let cerrada = reposo(false)
        cuadro(1.2)
        let inicio = abierta(.inicio)
        crecer(de: cerrada, a: inicio)
        _ = abierta(.inicio); cuadro(1.8)
        _ = abierta(.musica); cuadro(2.0, musica: d.musica)
        _ = abierta(.tiempo); cuadro(1.6, tiempo: d.corriendo)
        _ = abierta(.calendario); cuadro(2.2)
        let ultima = abierta(.bandeja); cuadro(1.8, bandeja: d.archivos)
        let conCancion = reposo(true)
        crecer(de: ultima, a: conCancion)
        _ = reposo(true); cuadro(1.6, musica: d.musica)
        e.siempre = antes

        guard let destino = CGImageDestinationCreateWithURL(archivo as CFURL, UTType.gif.identifier as CFString, cuadros.count, nil) else { return }
        CGImageDestinationSetProperties(destino, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        for (img, segundos) in cuadros {
            CGImageDestinationAddImage(destino, img, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: segundos, kCGImagePropertyGIFUnclampedDelayTime: segundos]] as CFDictionary)
        }
        CGImageDestinationFinalize(destino)
    }
}

/// Datos inventados para las imágenes: nada de la Mac real, salvo la batería.
@MainActor private struct Datos {
    let bateria = Bateria()
    let archivos = Bandeja()
    let corriendo = Temporizador()
    let musica = Musica(escuchar: false) { _ in }
    let video = Musica(escuchar: false) { _ in }
    let callada = Musica(escuchar: false) { _ in }
    let agenda: Calendario

    init() {
        Estado.enCaptura = true
        archivos.agregar(["/Applications/Safari.app", "/System/Library/CoreServices/Finder.app", "/etc/hosts"].map { URL(fileURLWithPath: $0) })
        corriendo.iniciar(segundos: 754)
        musica.recibir(Data(#"{"titulo":"\#(tr("Mi canción favorita", "My favorite song"))","artista":"\#(tr("Artista", "Artist"))","duracion":215,"segundos":83,"sonando":true}"#.utf8))
        video.recibir(Data(#"{"titulo":"\#(tr("Video de prueba", "Sample video"))","artista":"\#(tr("Canal", "Channel"))","duracion":634,"segundos":200,"sonando":true,"comandos":[0,1,2,3,24]}"#.utf8))
        let hoy = Fechas.calendario.startOfDay(for: Date())
        agenda = Calendario { _ in [
            Evento(id: "1", titulo: tr("Feriado de ejemplo", "Sample holiday"), inicio: hoy, fin: hoy + 86400, todoElDia: true, color: .green),
            Evento(id: "2", titulo: tr("Reunión de ejemplo con un nombre largo", "Sample meeting with a long name"), inicio: hoy + 34200, fin: hoy + 37800, todoElDia: false, color: .blue),
            Evento(id: "3", titulo: tr("Gimnasio", "Gym"), inicio: hoy + 66600, fin: hoy + 70200, todoElDia: false, color: .orange),
            Evento(id: "5", titulo: tr("Llamada de ejemplo con el equipo", "Sample team call"), inicio: Date() + 480, fin: Date() + 2000, todoElDia: false, color: .blue),
            Evento(id: "4", titulo: tr("Viaje", "Trip"), inicio: hoy + 3 * 86400, fin: hoy + 6 * 86400, todoElDia: true, color: .pink),
        ] }
        agenda.irAHoy()
        agenda.vigilar()
        RunLoop.main.run(until: Date() + 0.3)
    }
}
