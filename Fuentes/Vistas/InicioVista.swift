import SwiftUI

struct InicioVista: View {
    @ObservedObject var bateria: Bateria

    var body: some View {
        TimelineView(.everyMinute) { reloj in
            VStack(spacing: 0) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(reloj.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute())
                            .font(.system(size: 46, weight: .semibold, design: .rounded)).monospacedDigit()
                        Text(Fechas.largo(reloj.date)).font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.65))
                    }
                    Spacer()
                    HStack(spacing: 12) {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(tr("Batería", "Battery")).font(.system(size: 13, weight: .semibold))
                            Text(bateria.detalle).font(.system(size: 12)).foregroundStyle(.white.opacity(0.65))
                        }
                        anillo
                    }
                }
                Spacer(minLength: 8)
                semana(reloj.date)
            }
            .environment(\.locale, Fechas.idioma)
        }
    }

    private var anillo: some View {
        ZStack {
            Circle().stroke(.white.opacity(0.15), lineWidth: 5)
            Circle().trim(from: 0, to: CGFloat(bateria.nivel) / 100)
                .stroke(bateria.color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(bateria.nivel)").font(.system(size: 15, weight: .bold, design: .rounded)).monospacedDigit()
        }
        .frame(width: 50, height: 50)
        .accessibilityLabel(tr("Batería \(bateria.nivel) por ciento", "Battery \(bateria.nivel) percent"))
    }

    private func semana(_ hoy: Date) -> some View {
        let cal = Fechas.calendario
        let inicio = cal.dateInterval(of: .weekOfYear, for: hoy)?.start ?? hoy
        let letras = Fechas.iniciales
        return HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
                let dia = cal.date(byAdding: .day, value: i, to: inicio) ?? hoy
                let esHoy = cal.isDate(dia, inSameDayAs: hoy)
                HStack(spacing: 5) {
                    Text(letras[i]).foregroundStyle(esHoy ? .black.opacity(0.6) : .white.opacity(0.45))
                    Text("\(cal.component(.day, from: dia))").monospacedDigit().foregroundStyle(esHoy ? .black : .white.opacity(0.85))
                }
                .font(.system(size: 12, weight: .semibold))
                .frame(maxWidth: .infinity).frame(height: 26)
                .background { if esHoy { Capsule().fill(.white) } }
            }
        }
    }
}
