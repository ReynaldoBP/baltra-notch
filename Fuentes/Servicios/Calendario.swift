import EventKit
import SwiftUI

/// Mes que se ve en la isla y eventos de la app Calendario. Solo lee: nunca crea ni cambia eventos.
final class Calendario: ObservableObject {
    enum Permiso { case sinPedir, concedido, negado }

    /// Primer día del mes que se está viendo.
    @Published private(set) var mes: Date
    @Published private(set) var dia: Date
    @Published private(set) var eventos: [Date: [Evento]] = [:]
    @Published private(set) var permiso: Permiso

    /// Evento con hora que empieza dentro de los próximos minutos.
    @Published private(set) var proximo: Evento?
    /// Evento del último aviso y cuántos más empiezan a la misma hora.
    private(set) var avisado: (evento: Evento, otros: Int)?
    /// Se llama minutos antes de un evento y otra vez cuando empieza.
    var alAvisar: (() -> Void)?
    static let anticipacion: TimeInterval = 10 * 60

    private var agenda: [Evento] = []
    private var hechos = Set<String>()
    private var alarma: Timer?
    private let almacen = EKEventStore()
    private let cola = DispatchQueue(label: "baltranotch.calendario", qos: .userInitiated)
    private let leer: ((DateInterval) -> [Evento])?

    /// `leer` permite probar con eventos inventados, sin tocar el calendario real.
    init(leer: ((DateInterval) -> [Evento])? = nil) {
        self.leer = leer
        let hoy = Fechas.calendario.startOfDay(for: Date())
        dia = hoy
        mes = Self.primero(hoy)
        permiso = leer == nil ? Self.permisoActual() : .concedido
        NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: almacen, queue: .main) { [weak self] _ in self?.cargar(); self?.vigilar() }
        // Durante el reposo de la Mac las alarmas se detienen: al despertar se vuelve a calcular.
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in self?.vigilar() }
    }

    /// Relee las próximas 24 horas y programa el siguiente aviso.
    func vigilar() {
        guard permiso == .concedido else { return }
        let ahora = Date(), rango = DateInterval(start: ahora - 60, end: ahora + 86400)
        cola.async { [weak self] in
            guard let self else { return }
            let lista = (leer?(rango) ?? delSistema(rango)).filter { !$0.todoElDia && $0.avisar }.sorted { $0.inicio < $1.inicio }
            DispatchQueue.main.async { self.agenda = lista; self.revisar() }
        }
    }

    private func revisar() {
        let ahora = Date()
        let siguiente = agenda.first { $0.inicio > ahora && $0.inicio.timeIntervalSince(ahora) <= Self.anticipacion }
        if proximo != siguiente { proximo = siguiente }
        var nuevos: [Evento] = []
        for e in agenda {
            let falta = e.inicio.timeIntervalSince(ahora)
            let momento = falta > 0 && falta <= Self.anticipacion ? "antes" : falta <= 0 && falta > -60 ? "ya" : nil
            if let momento, hechos.insert("\(e.id)|\(e.inicio.timeIntervalSince1970)|\(momento)").inserted { nuevos.append(e) }
        }
        // Si coinciden uno que empieza y otro que se acerca, manda el que empieza.
        if let e = nuevos.first {
            avisado = (e, nuevos.filter { $0.inicio == e.inicio }.count - 1)
            alAvisar?()
        }
        let momentos = agenda.flatMap { [$0.inicio - Self.anticipacion, $0.inicio] }.filter { $0 > ahora }
        // Al menos una vez por hora se vuelve a leer, para ir cubriendo el día siguiente.
        let cuando = min(momentos.min() ?? .distantFuture, ahora + 3600)
        alarma?.invalidate()
        let t = Timer(fire: cuando + 0.05, interval: 0, repeats: false) { [weak self] _ in self?.vigilar() }
        t.tolerance = 1
        RunLoop.main.add(t, forMode: .common)
        alarma = t
    }

    static func falta(_ e: Evento, en ahora: Date = Date()) -> String {
        let m = Int((e.inicio.timeIntervalSince(ahora) / 60).rounded(.up))
        return m > 0 ? "\(m) min" : tr("Ahora", "Now")
    }

    private static func primero(_ d: Date) -> Date { Fechas.calendario.dateInterval(of: .month, for: d)?.start ?? d }

    private static func permisoActual() -> Permiso {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: return .concedido
        case .notDetermined: return .sinPedir
        default: return .negado
        }
    }

    /// Seis semanas completas, de lunes a domingo.
    var dias: [Date] {
        let inicio = Fechas.calendario.dateInterval(of: .weekOfYear, for: mes)?.start ?? mes
        return (0..<42).compactMap { Fechas.calendario.date(byAdding: .day, value: $0, to: inicio) }
    }

    func irAHoy() {
        dia = Fechas.calendario.startOfDay(for: Date())
        mes = Self.primero(dia)
        if leer == nil { permiso = Self.permisoActual() }
        cargar()
    }

    func mover(meses: Int) {
        mes = Fechas.calendario.date(byAdding: .month, value: meses, to: mes) ?? mes
        let hoy = Fechas.calendario.startOfDay(for: Date())
        dia = Fechas.calendario.isDate(hoy, equalTo: mes, toGranularity: .month) ? hoy : mes
        cargar()
    }

    func elegir(_ d: Date) {
        dia = d
        if !Fechas.calendario.isDate(d, equalTo: mes, toGranularity: .month) { mes = Self.primero(d); cargar() }
    }

    func pedirPermiso() {
        almacen.requestFullAccessToEvents { [weak self] _, _ in
            DispatchQueue.main.async { self?.permiso = Self.permisoActual(); self?.cargar(); self?.vigilar() }
        }
    }

    private func cargar() {
        guard permiso == .concedido, let a = dias.first, let u = dias.last,
              let b = Fechas.calendario.date(byAdding: .day, value: 1, to: u) else { return }
        let rango = DateInterval(start: a, end: b), pedido = mes
        cola.async { [weak self] in
            guard let self else { return }
            let lista = leer?(rango) ?? delSistema(rango)
            let porDia = Self.repartir(lista, en: rango)
            DispatchQueue.main.async { if self.mes == pedido { self.eventos = porDia } }
        }
    }

    private func delSistema(_ r: DateInterval) -> [Evento] {
        almacen.events(matching: almacen.predicateForEvents(withStart: r.start, end: r.end, calendars: nil)).filter { $0.status != .canceled }.map { e in
            Evento(id: "\(e.calendarItemIdentifier)-\(e.startDate.timeIntervalSince1970)", titulo: e.title ?? tr("Sin título", "Untitled"),
                   inicio: e.startDate, fin: e.endDate, todoElDia: e.isAllDay, color: Color(nsColor: e.calendar?.color ?? .systemBlue),
                   avisar: e.attendees?.first(where: \.isCurrentUser)?.participantStatus != .declined)
        }
    }

    /// Un evento de varios días aparece en cada uno; primero los de todo el día y luego por hora.
    static func repartir(_ lista: [Evento], en r: DateInterval) -> [Date: [Evento]] {
        var salida: [Date: [Evento]] = [:]
        for e in lista {
            var d = Fechas.calendario.startOfDay(for: max(e.inicio, r.start))
            repeat {
                salida[d, default: []].append(e)
                guard let s = Fechas.calendario.date(byAdding: .day, value: 1, to: d) else { break }
                d = s
            } while d < min(e.fin, r.end)
        }
        return salida.mapValues { $0.sorted { ($0.todoElDia ? 0 : 1, $0.inicio) < ($1.todoElDia ? 0 : 1, $1.inicio) } }
    }
}
