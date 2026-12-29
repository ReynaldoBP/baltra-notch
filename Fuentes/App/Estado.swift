import SwiftUI

final class Estado: ObservableObject {
    @Published var fase: Fase = .reposo
    @Published var aviso: Aviso = .cargador
    @Published var pestana: Pestana = .inicio
    /// Hay una cuenta regresiva: en reposo la isla se ensancha para mostrarla.
    @Published var conContador = false
    /// Está sonando música: en reposo se ve la carátula. El temporizador tiene prioridad.
    @Published var conMusica = false
    /// Falta poco para un evento del calendario.
    @Published var conEvento = false
    /// Mostrar información sin pasar el mouse. Apagado, solo aparece el temporizador.
    @Published var siempre = UserDefaults.standard.object(forKey: "siempre") as? Bool ?? true {
        didSet { UserDefaults.standard.set(siempre, forKey: "siempre") }
    }
    /// Hay archivos arrastrándose encima de la isla.
    @Published var recibiendo = false
    /// Archivo de la bandeja que tiene el mouse encima.
    @Published var senalado: URL?
    /// Medidas reales del notch; se leen de la pantalla.
    @Published var notch = CGSize(width: 220, height: 38)
    /// Se está sacando un archivo de la bandeja: no hay que cerrar la isla.
    var arrastrando = false
    /// Solo para las imágenes de desarrollo, que no saben dibujar controles nativos.
    static var enCaptura = false
    /// Solo para el GIF: fuerza un tamaño intermedio mientras la isla crece o se encoge.
    var tamanoForzado: CGSize?

    static let ventana = CGSize(width: 600, height: 260)

    var reposo: Reposo {
        if conContador { return .contador }
        guard siempre else { return .nada }
        if conEvento { return .evento }
        return conMusica ? .musica : .datos
    }

    private var anchoReposo: CGFloat {
        switch reposo { case .contador: 124; case .evento: 124; case .musica: 76; case .datos: 104; case .nada: 0 }
    }

    var tamano: CGSize {
        if let tamanoForzado { return tamanoForzado }
        return tamanoNormal
    }

    private var tamanoNormal: CGSize {
        switch fase {
        case .reposo: return CGSize(width: notch.width + anchoReposo, height: notch.height)
        case .aviso where aviso.alto: return CGSize(width: notch.width + 130, height: notch.height + 58)
        case .aviso: return CGSize(width: notch.width + 160, height: notch.height)
        case .abierta: return CGSize(width: 520, height: notch.height + (pestana == .calendario ? 190 : 148))
        }
    }
}
