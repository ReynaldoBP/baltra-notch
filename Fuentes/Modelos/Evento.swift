import SwiftUI

struct Evento: Identifiable, Equatable {
    let id: String
    let titulo: String
    let inicio: Date
    let fin: Date
    let todoElDia: Bool
    let color: Color
    /// Falso si rechazaste la invitación: se ve en la agenda, pero no avisa.
    var avisar = true
}
