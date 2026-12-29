import AppKit

/// Cuenta regresiva basada en la hora de fin, para que no se atrase aunque la Mac esté ocupada.
final class Temporizador: ObservableObject {
    enum Modo: Equatable {
        case listo, corriendo(fin: Date), pausado(restante: TimeInterval), terminado
        var enCurso: Bool {
            switch self {
            case .corriendo, .pausado: return true
            case .listo, .terminado: return false
            }
        }
    }

    @Published private(set) var modo: Modo = .listo
    /// Duración elegida, en segundos.
    @Published private(set) var duracion: TimeInterval = 5 * 60
    /// Total de la cuenta en curso (sube si se agrega un minuto).
    private(set) var total: TimeInterval = 5 * 60

    var alTerminar: (() -> Void)?
    private var reloj: Timer?
    private var actividad: NSObjectProtocol?
    private var campana: Timer?
    private static let sonido = NSSound(named: "Glass")

    var enCurso: Bool { modo.enCurso }
    var pausado: Bool { if case .pausado = modo { return true } else { return false } }

    func restante(en ahora: Date = Date()) -> TimeInterval {
        switch modo {
        case .listo: return duracion
        case .corriendo(let fin): return max(0, fin.timeIntervalSince(ahora))
        case .pausado(let r): return r
        case .terminado: return 0
        }
    }

    func elegir(minutos: Int) { duracion = TimeInterval(min(max(minutos, 1), 180) * 60) }

    func iniciar(segundos: TimeInterval? = nil) {
        total = segundos ?? duracion
        correr(total)
    }

    func alternarPausa() {
        switch modo {
        case .corriendo: let r = restante(); detenerReloj(); modo = .pausado(restante: r)
        case .pausado(let r): correr(r)
        default: break
        }
    }

    func sumarMinuto() {
        total += 60
        switch modo {
        case .corriendo: correr(restante() + 60)
        case .pausado(let r): modo = .pausado(restante: r + 60)
        default: break
        }
    }

    /// Cancela la cuenta o da por visto el aviso de que terminó.
    func detener() { detenerReloj(); callar(); modo = .listo }

    func callar() { campana?.invalidate(); campana = nil }

    private func correr(_ segundos: TimeInterval) {
        detenerReloj(); callar()
        let fin = Date().addingTimeInterval(segundos)
        modo = .corriendo(fin: fin)
        // Evita que macOS retrase el aviso por ahorro de energía; no impide que la Mac se duerma.
        actividad = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Temporizador")
        let t = Timer(fire: fin, interval: 0, repeats: false) { [weak self] _ in self?.terminar() }
        RunLoop.main.add(t, forMode: .common)
        reloj = t
    }

    private func detenerReloj() {
        reloj?.invalidate(); reloj = nil
        if let actividad { ProcessInfo.processInfo.endActivity(actividad) }
        actividad = nil
    }

    private func terminar() {
        detenerReloj()
        modo = .terminado
        var veces = 1
        Self.sonido?.play()
        campana = Timer.scheduledTimer(withTimeInterval: 1.4, repeats: true) { t in
            veces += 1
            Self.sonido?.stop(); Self.sonido?.play()
            if veces >= 4 { t.invalidate() }
        }
        alTerminar?()
    }

    static func texto(_ s: TimeInterval) -> String {
        let n = Int((s - 0.05).rounded(.up))
        let (h, m, seg) = (n / 3600, n / 60 % 60, n % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, seg) : String(format: "%d:%02d", m, seg)
    }
}
