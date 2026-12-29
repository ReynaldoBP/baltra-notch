import AppKit
import SwiftUI

/// Ventana transparente pegada al borde superior; nunca le quita el foco a otra app.
final class VentanaIsla: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    // Sin esto macOS la empuja debajo de la barra de menús.
    override func constrainFrameRect(_ r: NSRect, to _: NSScreen?) -> NSRect { r }
}

/// Los botones responden al primer clic aunque la isla no tenga el foco.
final class Lienzo: NSHostingView<IslaVista> {
    override func acceptsFirstMouse(for _: NSEvent?) -> Bool { true }
}
