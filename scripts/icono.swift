// Dibuja el ícono de la app. Uso: swift scripts/icono.swift <salida.png> [a|b|c]
import AppKit

let args = CommandLine.arguments
let variante = args.count > 2 ? args[2] : "a"
let lienzo = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4,
                              hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: lienzo)

func color(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
}
func punto(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x, y: y) }

/// El notch: cuelga del borde superior del ícono.
func notch(ancho: CGFloat, alto: CGFloat) {
    let x0 = 512 - ancho / 2, x1 = 512 + ancho / 2, arriba: CGFloat = 924, abajo = 924 - alto
    let p = NSBezierPath()
    p.move(to: punto(x0 - 36, arriba))
    p.curve(to: punto(x0, arriba - 36), controlPoint1: punto(x0 - 14, arriba), controlPoint2: punto(x0, arriba - 14))
    p.line(to: punto(x0, abajo + 62))
    p.curve(to: punto(x0 + 62, abajo), controlPoint1: punto(x0, abajo + 26), controlPoint2: punto(x0 + 26, abajo))
    p.line(to: punto(x1 - 62, abajo))
    p.curve(to: punto(x1, abajo + 62), controlPoint1: punto(x1 - 26, abajo), controlPoint2: punto(x1, abajo + 26))
    p.line(to: punto(x1, arriba - 36))
    p.curve(to: punto(x1 + 36, arriba), controlPoint1: punto(x1, arriba - 14), controlPoint2: punto(x1 + 14, arriba))
    p.close()
    color(0x0B0B0F).setFill(); p.fill()
}

func palmera(x: CGFloat, y: CGFloat, escala e: CGFloat, tono: NSColor) {
    tono.setStroke(); tono.setFill()
    let tronco = NSBezierPath()
    tronco.move(to: punto(x - 20 * e, y))
    tronco.curve(to: punto(x + 26 * e, y + 230 * e), controlPoint1: punto(x - 6 * e, y + 90 * e), controlPoint2: punto(x + 2 * e, y + 170 * e))
    tronco.lineWidth = 30 * e; tronco.lineCapStyle = .round; tronco.stroke()
    let c = punto(x + 26 * e, y + 232 * e)
    for (dx, dy, cx, cy) in [(-170.0, -30.0, -90.0, 80.0), (-120.0, 80.0, -40.0, 110.0), (30.0, 120.0, -10.0, 100.0), (150.0, 60.0, 60.0, 115.0), (180.0, -50.0, 110.0, 70.0)] {
        let fin = punto(c.x + dx * e, c.y + dy * e), h = NSBezierPath()
        h.move(to: c)
        h.curve(to: fin, controlPoint1: punto(c.x + cx * e * 0.5, c.y + cy * e), controlPoint2: punto(c.x + cx * e, c.y + cy * e))
        h.curve(to: c, controlPoint1: punto(c.x + cx * e * 0.8, c.y + (cy - 55) * e), controlPoint2: punto(c.x + cx * e * 0.3, c.y + (cy - 60) * e))
        h.fill()
    }
}

let forma = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
forma.addClip()
switch variante {
case "b": // noche
    NSGradient(colors: [color(0x1B1F4B), color(0x4B2A7B)])!.draw(in: forma, angle: 90)
    color(0xFFF3C4).setFill(); NSBezierPath(ovalIn: NSRect(x: 660, y: 480, width: 120, height: 120)).fill()
case "c": // mar
    NSGradient(colors: [color(0x0FA3B1), color(0xB5F1E8)])!.draw(in: forma, angle: 90)
default: // atardecer
    NSGradient(colors: [color(0xFFB45C), color(0xFF5C7A), color(0x6B3FD1)])!.draw(in: forma, angle: 90)
    color(0xFFE29A).setFill(); NSBezierPath(ovalIn: NSRect(x: 352, y: 210, width: 320, height: 320)).fill()
}
// mar
color(variante == "b" ? 0x14163A : variante == "c" ? 0x087E8B : 0x3A2A8C).setFill()
NSBezierPath(rect: NSRect(x: 100, y: 100, width: 824, height: 250)).fill()
// isla
let isla = NSBezierPath()
isla.move(to: punto(232, 318))
isla.curve(to: punto(792, 318), controlPoint1: punto(330, 452), controlPoint2: punto(694, 452))
isla.curve(to: punto(232, 318), controlPoint1: punto(694, 268), controlPoint2: punto(330, 268))
color(variante == "c" ? 0xFFE2A8 : 0x0B0B0F).setFill(); isla.fill()
palmera(x: 480, y: 385, escala: 1.12, tono: color(variante == "c" ? 0x12463F : 0x0B0B0F))
notch(ancho: 400, alto: 128)

NSGraphicsContext.restoreGraphicsState()
try lienzo.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[1]))
