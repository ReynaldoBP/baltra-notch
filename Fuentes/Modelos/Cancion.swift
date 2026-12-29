import AppKit

struct Cancion: Equatable {
    var app: String
    var titulo: String
    var artista: String
    var duracion: TimeInterval
    /// Lo que el reproductor acepta ahora mismo. Un video suelto de YouTube no tiene anterior ni siguiente.
    var tieneAnterior = true
    var tieneSiguiente = true
    var sePuedeAdelantar = true

    /// Nombre visible del reproductor, por ejemplo «Google Chrome».
    var reproductor: String {
        guard let u = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app) else { return "" }
        return FileManager.default.displayName(atPath: u.path).replacingOccurrences(of: ".app", with: "")
    }
}
