import AppKit
import Combine

/// Une todo: coloca la ventana, decide cuándo se abre y se cierra, y qué avisos se muestran.
final class Controlador: NSObject, NSApplicationDelegate {
    let estado = Estado()
    let bateria = Bateria()
    let tiempo = Temporizador()
    let bandeja = Bandeja()
    let musica: Musica
    let calendario: Calendario

    init(musica: Musica = Musica(), calendario: Calendario = Calendario()) {
        self.musica = musica
        self.calendario = calendario
    }

    private(set) var ventana: VentanaIsla!
    private var monitor: Any?
    private var vigia: Timer?
    private var pendiente: DispatchWorkItem?
    private var fueraDesde: Date?
    /// Se abrió con el teclado: no se cierra hasta que el mouse entre y salga, se haga clic afuera o se repita el atajo.
    private(set) var fijada = false
    private var atajo: Atajo?
    private var conteoArrastre = 0
    private var avisoActual = 0
    private var enlaces = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_: Notification) {
        ventana = crearVentana()
        ubicar()
        NotificationCenter.default.addObserver(self, selector: #selector(ubicar),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        escucharMouse()
        conectarAvisos()
        calendario.vigilar()
    }

    private func crearVentana() -> VentanaIsla {
        let v = VentanaIsla(contentRect: NSRect(origin: .zero, size: Estado.ventana),
                            styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        v.isOpaque = false
        v.backgroundColor = .clear
        v.hasShadow = false
        v.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        v.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        v.hidesOnDeactivate = false
        v.ignoresMouseEvents = true
        let vista = Lienzo(rootView: IslaVista(estado: estado, bateria: bateria, tiempo: tiempo, bandeja: bandeja, musica: musica, calendario: calendario))
        vista.sizingOptions = []
        v.contentView = vista
        return v
    }

    private func escucharMouse() {
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDown, .leftMouseDragged]) { [weak self] e in
            guard let self else { return }
            if e.type == .leftMouseDown {
                conteoArrastre = NSPasteboard(name: .drag).changeCount
                if fijada { cerrar() }
                return
            }
            revisarEntrada(arrastre: e.type == .leftMouseDragged)
        }
        atajo = Atajo { [weak self] in self?.alternar() }
    }

    /// Cada servicio informa sus cambios; aquí se decide cómo reacciona la isla.
    private func conectarAvisos() {
        bateria.alCambiarCargador = { [weak self] in self?.avisar(.cargador, segundos: 3) }
        bateria.alBajar = { [weak self] in self?.avisar(.bateriaBaja, segundos: 5) }
        tiempo.alTerminar = { [weak self] in
            guard let self else { return }
            estado.pestana = .tiempo
            avisar(.tiempo, segundos: 15)
        }
        tiempo.$modo.map(\.enCurso).removeDuplicates().sink { [weak self] in self?.estado.conContador = $0 }.store(in: &enlaces)
        musica.$sonando.removeDuplicates().sink { [weak self] in self?.estado.conMusica = $0 }.store(in: &enlaces)
        musica.$cancion.combineLatest(musica.$sonando).filter { $1 }.compactMap { c, _ in c.map { $0.titulo + "\n" + $0.artista } }
            .removeDuplicates().receive(on: DispatchQueue.main).sink { [weak self] _ in
                guard let self, estado.siempre, !estado.conContador else { return }
                avisar(.cancion, segundos: 3.5)
            }.store(in: &enlaces)
        calendario.$proximo.map { $0 != nil }.removeDuplicates().sink { [weak self] in self?.estado.conEvento = $0 }.store(in: &enlaces)
        calendario.alAvisar = { [weak self] in self?.avisar(.evento, segundos: 8) }
        estado.$fase.combineLatest(estado.$pestana).map { $0 == .abierta && $1 == .calendario }
            .removeDuplicates().filter { $0 }.sink { [weak self] _ in self?.calendario.irAHoy() }.store(in: &enlaces)
    }

    /// Se coloca sobre la pantalla que tiene notch; si no hay ninguna (tapa cerrada), se oculta.
    @objc private func ubicar() {
        guard let p = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }),
              let izq = p.auxiliaryTopLeftArea, let der = p.auxiliaryTopRightArea else {
            cerrar(); ventana.orderOut(nil); return
        }
        estado.notch = CGSize(width: der.minX - izq.maxX, height: p.safeAreaInsets.top)
        let t = Estado.ventana
        ventana.setFrame(NSRect(x: (izq.maxX + der.minX) / 2 - t.width / 2, y: p.frame.maxY - t.height,
                                width: t.width, height: t.height), display: true)
        ventana.orderFrontRegardless()
    }

    /// Zona de la pantalla que ocupa la isla; se extiende hacia arriba para incluir el borde.
    func zona(_ tamano: CGSize, margen: CGFloat = 0) -> NSRect {
        let f = ventana.frame
        return NSRect(x: f.midX - tamano.width / 2 - margen, y: f.maxY - tamano.height - margen,
                      width: tamano.width + margen * 2, height: tamano.height + margen + 10)
    }

    private func revisarEntrada(arrastre: Bool) {
        guard estado.fase != .abierta, ventana.isVisible else { return }
        // Al arrastrar un archivo, la zona es más amplia para que sea fácil acertar.
        let area = zona(estado.tamano, margen: arrastre ? 24 : 0)
        guard area.contains(NSEvent.mouseLocation), !arrastre || traeArchivos() else {
            pendiente?.cancel(); pendiente = nil; return
        }
        guard pendiente == nil else { return }
        // Pequeña espera para que no se abra al pasar de largo.
        let tarea = DispatchWorkItem { [weak self] in
            guard let self else { return }
            pendiente = nil
            guard area.contains(NSEvent.mouseLocation) else { return }
            if arrastre { estado.pestana = .bandeja } else { elegirPestana() }
            abrir()
        }
        pendiente = tarea
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.09, execute: tarea)
    }

    /// Distingue un arrastre de archivos de mover una ventana o seleccionar texto.
    private func traeArchivos() -> Bool {
        let p = NSPasteboard(name: .drag)
        return p.changeCount != conteoArrastre && p.types?.contains(.fileURL) == true
    }

    /// Abre directamente lo que la isla estaba mostrando.
    private func elegirPestana() {
        if estado.fase == .aviso, estado.aviso == .cancion { estado.pestana = .musica; return }
        if estado.fase == .aviso, estado.aviso == .evento { estado.pestana = .calendario; return }
        if estado.fase == .aviso, estado.aviso == .tiempo { estado.pestana = .tiempo; return }
        switch estado.reposo {
        case .contador: estado.pestana = .tiempo
        case .evento: estado.pestana = .calendario
        case .musica: estado.pestana = .musica
        case .datos: estado.pestana = .inicio
        case .nada: break
        }
    }

    func alternar() {
        guard ventana.isVisible else { return }
        if estado.fase == .abierta { cerrar(); return }
        elegirPestana()
        abrir()
        fijada = true
    }

    func abrir() {
        tiempo.callar()
        estado.fase = .abierta
        ventana.ignoresMouseEvents = false
        fueraDesde = nil
        vigia?.invalidate()
        // Solo corre mientras está abierta. En modo normal se pausa si hay un menú desplegado.
        vigia = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in self?.revisarSalida() }
    }

    private func revisarSalida() {
        // Mientras se arrastra la barra de la canción, la isla no se cierra aunque el mouse se salga.
        let moviendoBarra = musica.arrastre != nil && NSEvent.pressedMouseButtons & 1 != 0
        if estado.arrastrando || moviendoBarra { fueraDesde = nil; return }
        if zona(estado.tamano, margen: 8).contains(NSEvent.mouseLocation) { fueraDesde = nil; fijada = false; return }
        if fijada { return }
        let desde = fueraDesde ?? Date()
        fueraDesde = desde
        if Date().timeIntervalSince(desde) > 0.22 { cerrar() }
    }

    func cerrar() {
        vigia?.invalidate(); vigia = nil
        fijada = false
        musica.arrastre = nil
        ventana.ignoresMouseEvents = true
        estado.fase = .reposo
    }

    private func avisar(_ cual: Aviso, segundos: Double) {
        guard estado.fase != .abierta, !(estado.fase == .aviso && estado.aviso.prioridad > cual.prioridad) else { return }
        avisoActual += 1
        let este = avisoActual
        estado.aviso = cual
        estado.fase = .aviso
        DispatchQueue.main.asyncAfter(deadline: .now() + segundos) { [weak self] in
            guard let self, este == avisoActual, estado.fase == .aviso else { return }
            estado.fase = .reposo
        }
    }
}
