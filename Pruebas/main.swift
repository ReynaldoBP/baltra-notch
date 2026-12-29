import AppKit
import SwiftUI

var fallos = 0, total = 0
func ver(_ n: String, _ ok: Bool) { total += 1; if !ok { fallos += 1 }; print(ok ? "OK  " : "MAL ", n) }
func esperar(_ s: Double) { RunLoop.main.run(until: Date() + s) }

Idioma.ingles = false // los clics se calculan con los textos en español
NSApplication.shared.setActivationPolicy(.accessory)
let cal = Fechas.calendario, hoy = cal.startOfDay(for: Date())
var ordenes: [Musica.Orden] = [], eventos: [Evento] = []
let c = Controlador(musica: Musica(escuchar: false) { ordenes.append($0) }, calendario: Calendario { _ in eventos })
c.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
let e = c.estado, t = c.tiempo, m = c.musica, k = c.calendario
let siempreAntes = e.siempre
e.siempre = true
esperar(0.4)

func clic(_ x: Double, _ y: Double) {
    for tipo in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        c.ventana.sendEvent(NSEvent.mouseEvent(with: tipo, location: NSPoint(x: x, y: Estado.ventana.height - y), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: c.ventana.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!)
        esperar(0.04)
    }
    esperar(0.3)
}
func arrastrar(de x0: Double, a x1: Double, y: Double) {
    for (tipo, x) in [(NSEvent.EventType.leftMouseDown, x0), (.leftMouseDragged, (x0 + x1) / 2), (.leftMouseDragged, x1), (.leftMouseUp, x1)] {
        c.ventana.sendEvent(NSEvent.mouseEvent(with: tipo, location: NSPoint(x: x, y: Estado.ventana.height - y), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: c.ventana.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!)
        esperar(0.05)
    }
    esperar(0.2)
}
func abrir() { e.arrastrando = true; c.abrir(); esperar(0.5) }
func cerrar() { e.arrastrando = false; c.cerrar(); esperar(0.1) }
func suena(_ json: String) { m.recibir(Data(json.utf8)); esperar(0.1) }
func evento(_ id: String, _ s: Double, dia: Bool = false, avisa: Bool = true) -> Evento {
    Evento(id: id, titulo: id, inicio: Date() + s, fin: Date() + s + 1800, todoElDia: dia, color: .red, avisar: avisa)
}

// Isla
ver("en reposo muestra dia y bateria y deja pasar los clics", e.reposo == .datos && c.ventana.ignoresMouseEvents)
c.abrir(); esperar(0.8); ver("sin mouse encima se cierra sola", e.fase == .reposo)
c.alternar(); esperar(0.6); ver("con el atajo queda abierta", e.fase == .abierta && c.fijada); c.alternar()
ver("el atajo la cierra", e.fase == .reposo)
ver("bateria baja avisa al cruzar 20 y 10", Bateria.cruzaLimite(de: 21, a: 20, enchufada: false) && !Bateria.cruzaLimite(de: 20, a: 19, enchufada: false) && !Bateria.cruzaLimite(de: 21, a: 20, enchufada: true))

// Temporizador
abrir(); clic(137, 20); ver("pestaña temporizador", e.pestana == .tiempo)
clic(505, 84); ver("iniciar", t.enCurso && e.conContador)
clic(505, 84); let r = t.restante(); esperar(0.3); ver("pausar", t.pausado && t.restante() == r)
clic(433, 84); ver("cancelar", t.modo == .listo)
cerrar(); var fin: Date?; let sus = t.$modo.sink { if $0 == .terminado { fin = Date() } }
let ini = Date(); t.iniciar(segundos: 1); esperar(1.4)
ver("termina a tiempo y avisa", fin.map { abs($0.timeIntervalSince(ini) - 1) < 0.1 } == true && e.aviso == .tiempo && e.fase == .aviso)
t.detener(); cerrar()

// Bandeja
let archivo = URL(fileURLWithPath: "/etc/hosts")
c.bandeja.agregar([archivo, archivo, URL(string: "https://x.test")!]); ver("bandeja sin duplicados ni enlaces", c.bandeja.archivos == [archivo])
abrir(); clic(498, 20); ver("pestaña bandeja", e.pestana == .bandeja)
c.bandeja.vaciar(); ver("vaciar no borra el archivo", FileManager.default.fileExists(atPath: archivo.path)); cerrar()

// Música
let foto = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 4, pixelsHigh: 4, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!.representation(using: .png, properties: [:])!.base64EncodedString()
let hace10 = Date().timeIntervalSince1970 - 10
suena(#"{"titulo":"Uno","artista":"A","app":"com.google.Chrome","duracion":200,"segundos":50,"fecha":\#(hace10),"sonando":true}"#)
suena(#"{"caratulaDe":"Otra","imagen":"\#(foto)"}"#); ver("ignora la caratula de otra cancion", m.caratula == nil)
suena(#"{"caratulaDe":"Uno","imagen":"\#(foto)"}"#)
ver("lee cancion, caratula y avance", m.cancion?.titulo == "Uno" && m.caratula != nil && abs(m.transcurrido() - 60) < 1)
ver("al cambiar de cancion crece sola", e.fase == .aviso && e.aviso == .cancion)
esperar(3.6); ver("y queda la caratula en reposo", e.fase == .reposo && e.reposo == .musica)
suena(#"{"titulo":"Uno","artista":"A","app":"com.google.Chrome","duracion":200,"segundos":61,"fecha":\#(Date().timeIntervalSince1970),"sonando":true}"#)
ver("avanzar no repite el aviso ni pierde la caratula", e.fase == .reposo && m.caratula != nil)
c.alternar(); esperar(0.5); e.arrastrando = true; ver("se abre en musica", e.pestana == .musica)
clic(299, 145); clic(432, 145); ver("anterior y siguiente", ordenes == [.anterior, .siguiente])
clic(365, 145); ver("pausa responde al instante", ordenes.last == .alternar && !m.sonando)
esperar(2.5); ver("si el reproductor no confirma, vuelve a lo real", m.sonando)
ordenes = []; clic(365, 99); esperar(0.1)
if case .mover(let s)? = ordenes.last { ver("clic en la barra salta ahi", abs(s - 100) < 2 && abs(m.transcurrido() - s) < 1.5 && m.arrastre == nil) } else { ver("clic en la barra salta ahi", false) }
arrastrar(de: 220, a: 700, y: 99); ver("arrastrar manda una sola orden y respeta el final", ordenes.count == 2 && ordenes.last == .mover(200))
m.arrastre = 50; c.cerrar(); ver("al cerrar no queda la barra trabada", m.arrastre == nil); abrir()
suena(#"{"titulo":"Video","artista":"Canal","app":"com.google.Chrome","duracion":600,"segundos":0,"fecha":\#(Date().timeIntervalSince1970),"sonando":true,"comandos":[0,1,2,3,24]}"#); e.fase = .abierta; e.pestana = .musica; esperar(0.4)
ordenes = []; clic(299, 145); clic(432, 145); ver("en un video no hay anterior ni siguiente", ordenes.isEmpty)
clic(365, 145); ver("pero si pausa", ordenes == [.alternar])
suena(#"{"titulo":"En vivo","artista":"Canal","duracion":600,"segundos":0,"sonando":true,"comandos":[0,1,2]}"#); esperar(0.3)
ordenes = []; clic(365, 99); ver("si no deja adelantar, la barra no hace nada", ordenes.isEmpty)
suena(#"{"titulo":"Uno","artista":"A","duracion":200,"segundos":61,"sonando":true,"comandos":[0,1,2,3,4,5,24]}"#)
suena("basura"); ver("ignora datos dañados", m.cancion?.titulo == "Uno")
suena("{}"); cerrar(); ver("al detener se limpia", m.cancion == nil && e.reposo == .datos)

// Calendario
let x = hoy + 82800
eventos = [Evento(id: "noche", titulo: "Noche", inicio: x, fin: x + 7200, todoElDia: false, color: .red, avisar: false),
           Evento(id: "todo", titulo: "Todo", inicio: hoy, fin: cal.date(byAdding: .day, value: 1, to: hoy)!, todoElDia: true, color: .red)]
abrir(); clic(465, 20); ver("eventos por dia y en orden", k.eventos[hoy]?.map(\.id) == ["todo", "noche"] && k.eventos[cal.date(byAdding: .day, value: 1, to: hoy)!]?.map(\.id) == ["noche"])
let meta = k.dias[16]; clic(144, 133); ver("clic en un dia", k.dia == meta && cal.component(.weekday, from: k.dias[0]) == 2)
let mes = k.mes; clic(275, 50); ver("mes siguiente", k.mes == cal.date(byAdding: .month, value: 1, to: mes)!); cerrar()
eventos = [evento("dia", 300, dia: true), evento("rechazado", 300, avisa: false)]; k.vigilar(); esperar(0.2)
ver("no avisa de todo el dia ni rechazados", k.proximo == nil && e.fase == .reposo)
eventos = [evento("cerca", 601)]; k.vigilar(); esperar(2.4); ver("avisa 10 min antes", e.fase == .aviso && e.aviso == .evento)
cerrar(); ver("y deja la cuenta en reposo", e.reposo == .evento)
eventos = [evento("ya", 1)]; k.vigilar(); esperar(0.2); cerrar(); esperar(2.2); ver("avisa al empezar", e.aviso == .evento && e.fase == .aviso)

e.siempre = siempreAntes
print("\(total) pruebas, \(fallos) fallos"); exit(fallos == 0 ? 0 : 1)
