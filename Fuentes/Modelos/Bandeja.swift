import Foundation

/// Archivos dejados en la isla. Solo guarda dónde están: nunca los copia, mueve ni borra.
final class Bandeja: ObservableObject {
    @Published private(set) var archivos: [URL] = []

    func agregar(_ urls: [URL]) {
        for u in urls where u.isFileURL && !archivos.contains(u) { archivos.append(u) }
    }
    func quitar(_ u: URL) { archivos.removeAll { $0 == u } }
    func vaciar() { archivos.removeAll() }
}
