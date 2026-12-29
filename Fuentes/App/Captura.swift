import AppKit
import SwiftUI

/// Solo para desarrollo: guarda una imagen de cada estado de la isla, con datos inventados.
enum Captura {
    @MainActor static func guardar(en carpeta: URL) {
        Estado.enCaptura = true
        let bateria = Bateria()
        let archivos = Bandeja()
        archivos.agregar(["/Applications/Safari.app", "/System/Library/CoreServices/Finder.app", "/etc/hosts"].map { URL(fileURLWithPath: $0) })
        let corriendo = Temporizador()
        corriendo.iniciar(segundos: 754)
        let musica = Musica(escuchar: false) { _ in }
        musica.recibir(Data(#"{"titulo":"Canción de prueba con un título bastante largo para ver el corte","artista":"Artista","duracion":215,"segundos":83,"sonando":true}"#.utf8))
        let video = Musica(escuchar: false) { _ in }
        video.recibir(Data(#"{"titulo":"Video de prueba","artista":"Canal","duracion":634,"segundos":200,"sonando":true,"comandos":[0,1,2,3,24]}"#.utf8))
        let callada = Musica(escuchar: false) { _ in }
        let hoy = Fechas.calendario.startOfDay(for: Date())
        let agenda = Calendario { _ in [
            Evento(id: "1", titulo: "Feriado de ejemplo", inicio: hoy, fin: hoy + 86400, todoElDia: true, color: .green),
            Evento(id: "2", titulo: "Reunión de ejemplo con un nombre largo", inicio: hoy + 34200, fin: hoy + 37800, todoElDia: false, color: .blue),
            Evento(id: "3", titulo: "Gimnasio", inicio: hoy + 66600, fin: hoy + 70200, todoElDia: false, color: .orange),
            Evento(id: "5", titulo: "Llamada de ejemplo con el equipo", inicio: Date() + 480, fin: Date() + 2000, todoElDia: false, color: .blue),
            Evento(id: "4", titulo: "Viaje", inicio: hoy + 3 * 86400, fin: hoy + 6 * 86400, todoElDia: true, color: .pink),
        ] }
        agenda.irAHoy()
        agenda.vigilar()
        RunLoop.main.run(until: Date() + 0.3)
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
}
