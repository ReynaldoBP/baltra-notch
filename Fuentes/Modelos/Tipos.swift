enum Fase: Equatable { case reposo, aviso, abierta }

enum Aviso {
    case cargador, bateriaBaja, cancion, evento, tiempo
    /// Un aviso no reemplaza a otro más importante.
    var prioridad: Int { switch self { case .tiempo: 3; case .evento: 2; default: 1 } }
    /// Los que muestran título crecen hacia abajo.
    var alto: Bool { self == .cancion || self == .evento }
}

/// Lo que se ve en reposo, de mayor a menor prioridad.
enum Reposo { case contador, evento, musica, datos, nada }

enum Pestana: CaseIterable {
    case inicio, musica, tiempo, calendario, bandeja
    /// Van a cada lado del notch, para no quedar escondidas detrás de él.
    static let izquierda: [Pestana] = [.inicio, .musica, .tiempo]
    static let derecha: [Pestana] = [.calendario, .bandeja]
    var icono: String { switch self { case .inicio: "house.fill"; case .musica: "music.note"; case .tiempo: "timer"; case .calendario: "calendar"; case .bandeja: "tray.fill" } }
    var nombre: String { switch self { case .inicio: tr("Inicio", "Home"); case .musica: tr("Música", "Music"); case .tiempo: tr("Temporizador", "Timer"); case .calendario: tr("Calendario", "Calendar"); case .bandeja: tr("Bandeja", "Tray") } }
}
