import Foundation
import IOKit.ps

/// Estado de la batería. macOS avisa cuando cambia, así que no hace falta consultarla a cada rato.
final class Bateria: ObservableObject {
    @Published private(set) var nivel = 100
    @Published private(set) var enchufada = false
    @Published private(set) var cargando = false
    @Published private(set) var minutos: Int?

    /// Se llama al conectar o desconectar el cargador.
    var alCambiarCargador: (() -> Void)?
    /// Se llama una vez al bajar a 20 % y otra al bajar a 10 %.
    var alBajar: (() -> Void)?
    private var fuente: CFRunLoopSource?

    init() {
        leer()
        let yo = Unmanaged.passUnretained(self).toOpaque()
        fuente = IOPSNotificationCreateRunLoopSource({ contexto in
            guard let contexto else { return }
            Unmanaged<Bateria>.fromOpaque(contexto).takeUnretainedValue().leer(avisar: true)
        }, yo)?.takeRetainedValue()
        if let fuente { CFRunLoopAddSource(CFRunLoopGetMain(), fuente, .commonModes) }
    }

    private func leer(avisar: Bool = false) {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let lista = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef],
              let origen = lista.first,
              let d = IOPSGetPowerSourceDescription(info, origen)?.takeUnretainedValue() as? [String: Any]
        else { return }
        let antes = enchufada, nivelAntes = nivel
        let maximo = max(d[kIOPSMaxCapacityKey] as? Int ?? 100, 1)
        nivel = (d[kIOPSCurrentCapacityKey] as? Int ?? 0) * 100 / maximo
        enchufada = d[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue
        cargando = d[kIOPSIsChargingKey] as? Bool ?? false
        let m = d[cargando ? kIOPSTimeToFullChargeKey : kIOPSTimeToEmptyKey] as? Int ?? -1
        minutos = m > 0 ? m : nil
        if avisar && antes != enchufada { alCambiarCargador?() }
        else if avisar && Self.cruzaLimite(de: nivelAntes, a: nivel, enchufada: enchufada) { alBajar?() }
    }

    static func cruzaLimite(de antes: Int, a ahora: Int, enchufada: Bool) -> Bool {
        !enchufada && [20, 10].contains { antes > $0 && ahora <= $0 }
    }

    var detalle: String {
        if enchufada && !cargando { return nivel >= 100 ? tr("Carga completa", "Fully charged") : tr("Conectada", "Plugged in") }
        guard let minutos else { return cargando ? tr("Cargando", "Charging") : tr("Con batería", "On battery") }
        let texto = minutos >= 60 ? "\(minutos / 60) h \(minutos % 60) min" : "\(minutos) min"
        return cargando ? tr("Llena en \(texto)", "Full in \(texto)") : tr("Quedan \(texto)", "\(texto) left")
    }
}
