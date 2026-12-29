import AppKit

/// Lo que suena en la Mac, sin importar en qué app: Chrome, Safari, Música, Spotify…
///
/// Usa MediaRemote, la misma fuente que el control «Ahora suena» de macOS. No es una interfaz pública y Apple
/// solo responde a sus propios programas, por eso se consulta a través de osascript. No pide permisos.
/// Puente.framework no tiene código: solo describe a osascript la función que entrega la carátula.
/// Si una versión de macOS la cierra, la isla sigue funcionando sin la parte de música.
final class Musica: ObservableObject {
    enum Orden: Equatable {
        case alternar, siguiente, anterior, mover(TimeInterval)
        /// Códigos de MediaRemote.
        var argumentos: [String] {
            switch self {
            case .alternar: ["2"]
            case .siguiente: ["4"]
            case .anterior: ["5"]
            case .mover(let s): ["24", String(s)]
            }
        }
    }

    @Published private(set) var cancion: Cancion?
    @Published private(set) var sonando = false
    @Published private(set) var caratula: NSImage?
    /// Segundo que se está eligiendo mientras se arrastra la barra.
    @Published var arrastre: TimeInterval?
    private(set) var posicion: (segundos: TimeInterval, fecha: Date) = (0, Date())

    private struct Linea: Decodable {
        var titulo: String?, artista: String?, app: String?, caratulaDe: String?, imagen: String?
        var duracion: Double?, segundos: Double?, fecha: Double?, sonando: Bool?
        var comandos: [Int]?
    }
    private var ultima: Linea?
    private var recibidas = 0
    private var resto = Data()
    private var espera: TimeInterval = 2
    private let mandar: (Orden) -> Void

    init(escuchar: Bool = true, mandar: @escaping (Orden) -> Void = Musica.enviar) {
        self.mandar = mandar
        if escuchar { lanzar() }
    }

    func transcurrido(en ahora: Date = Date()) -> TimeInterval {
        let s = posicion.segundos + (sonando ? ahora.timeIntervalSince(posicion.fecha) : 0)
        return min(max(0, s), cancion?.duracion ?? 0)
    }

    /// Una línea por cada cambio; «{}» cuando no suena nada.
    func recibir(_ datos: Data) {
        guard let l = try? JSONDecoder().decode(Linea.self, from: datos) else { return }
        if let de = l.caratulaDe {
            if de == cancion?.titulo, let b = l.imagen, let d = Data(base64Encoded: b), let i = NSImage(data: d) { caratula = i }
            return
        }
        recibidas += 1
        aplicar(l)
        ultima = l
    }

    private func aplicar(_ l: Linea) {
        guard let titulo = l.titulo, !titulo.isEmpty else {
            cancion = nil; sonando = false; caratula = nil; arrastre = nil
            return
        }
        let acepta = { (n: Int) in l.comandos?.contains(n) ?? true }
        let nueva = Cancion(app: l.app ?? "", titulo: titulo, artista: l.artista ?? "", duracion: l.duracion ?? 0,
                            tieneAnterior: acepta(5), tieneSiguiente: acepta(4), sePuedeAdelantar: acepta(24))
        if cancion?.titulo != nueva.titulo || cancion?.artista != nueva.artista { caratula = nil; arrastre = nil }
        posicion = (l.segundos ?? 0, l.fecha.flatMap { $0 > 0 ? Date(timeIntervalSince1970: $0) : nil } ?? Date())
        if cancion != nueva { cancion = nueva }
        if sonando != (l.sonando ?? false) { sonando = l.sonando ?? false }
    }

    func siguiente() { mandar(.siguiente) }
    func anterior() { mandar(.anterior) }

    /// El botón responde al instante; si el reproductor no confirma, vuelve a su estado real.
    func alternar() {
        guard cancion != nil else { return }
        mandar(.alternar)
        posicion = (transcurrido(), Date())
        sonando.toggle()
        confirmar()
    }

    /// Suelta la barra: salta al segundo elegido.
    func soltarBarra() {
        guard let s = arrastre else { return }
        arrastre = nil
        mandar(.mover(s))
        posicion = (s, Date())
        confirmar()
    }

    private func confirmar() {
        let antes = recibidas
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            guard let self, recibidas == antes, let ultima else { return }
            aplicar(ultima)
        }
    }

    // MARK: Conexión con macOS

    private func lanzar() {
        let p = Process(), salida = Pipe(), inicio = Date()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        // Se renueva cada hora aproximadamente, para no acumular memoria.
        p.arguments = ["-l", "JavaScript", Self.recurso("escuchar", "js"), "3600", Self.recurso("Puente", "framework")]
        p.standardOutput = salida
        p.standardError = FileHandle.nullDevice
        salida.fileHandleForReading.readabilityHandler = { [weak self] h in
            let d = h.availableData
            if d.isEmpty { h.readabilityHandler = nil; return }
            DispatchQueue.main.async { self?.acumular(d) }
        }
        p.terminationHandler = { [weak self] _ in
            DispatchQueue.main.async {
                guard let self else { return }
                self.resto = Data()
                // Si falla enseguida, reintenta cada vez más espaciado.
                let fallo = Date().timeIntervalSince(inicio) < 10
                if fallo { self.recibir(Data("{}".utf8)) }
                self.espera = fallo ? min(self.espera * 2, 600) : 1
                DispatchQueue.main.asyncAfter(deadline: .now() + self.espera) { [weak self] in self?.lanzar() }
            }
        }
        try? p.run()
    }

    private func acumular(_ d: Data) {
        resto.append(d)
        while let n = resto.firstIndex(of: 10) {
            recibir(resto[resto.startIndex..<n])
            resto = Data(resto[(n + 1)...])
        }
    }

    static func enviar(_ o: Orden) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        p.arguments = ["-l", "JavaScript", recurso("ordenar", "js")] + o.argumentos
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        try? p.run()
    }

    /// Archivo de Recursos dentro de la app.
    private static func recurso(_ nombre: String, _ tipo: String) -> String {
        Bundle.main.path(forResource: nombre, ofType: tipo) ?? ""
    }
}
