import Foundation

/// Fechas en español de Ecuador, con la semana desde el lunes.
enum Fechas {
    static let idioma = Locale(identifier: "es_EC")

    static let calendario: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.locale = idioma
        c.firstWeekday = 2
        return c
    }()

    /// Crear un formateador es lento y el calendario usa decenas por dibujo, así que se guardan. Solo desde el hilo principal.
    private static var formateadores: [String: DateFormatter] = [:]

    /// Texto con la primera letra en mayúscula, por ejemplo «Lunes 28 de diciembre».
    static func texto(_ d: Date, _ formato: String) -> String {
        let f = formateadores[formato] ?? {
            let nuevo = DateFormatter()
            nuevo.locale = idioma
            nuevo.dateFormat = formato
            formateadores[formato] = nuevo
            return nuevo
        }()
        let s = f.string(from: d)
        return s.prefix(1).uppercased() + s.dropFirst()
    }
}
