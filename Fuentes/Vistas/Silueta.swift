import SwiftUI

/// Silueta del notch: esquinas de arriba hacia afuera, para que nazca del borde, y de abajo redondeadas.
struct Silueta: Shape {
    var arriba: CGFloat
    var abajo: CGFloat
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { .init(arriba, abajo) }
        set { arriba = newValue.first; abajo = newValue.second }
    }
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX - arriba, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.minX, y: r.minY + arriba), control: CGPoint(x: r.minX, y: r.minY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY - abajo))
        p.addQuadCurve(to: CGPoint(x: r.minX + abajo, y: r.maxY), control: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.maxX - abajo, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.maxY - abajo), control: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + arriba))
        p.addQuadCurve(to: CGPoint(x: r.maxX + arriba, y: r.minY), control: CGPoint(x: r.maxX, y: r.minY))
        p.closeSubpath()
        return p
    }
}
