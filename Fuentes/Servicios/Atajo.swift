import Carbon.HIToolbox

/// Atajo global ⌃⌥I para abrir o cerrar la isla. Este tipo de atajo no pide permisos ni ve lo que se escribe.
final class Atajo {
    private var referencia: EventHotKeyRef?
    private var manejador: EventHandlerRef?
    private let accion: () -> Void

    init(accion: @escaping () -> Void) {
        self.accion = accion
        var tipo = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, yo in
            guard let yo else { return noErr }
            Unmanaged<Atajo>.fromOpaque(yo).takeUnretainedValue().accion()
            return noErr
        }, 1, &tipo, Unmanaged.passUnretained(self).toOpaque(), &manejador)
        RegisterEventHotKey(UInt32(kVK_ANSI_I), UInt32(controlKey | optionKey),
                            EventHotKeyID(signature: 0x49534C41, id: 1), GetApplicationEventTarget(), 0, &referencia)
    }

    deinit {
        if let referencia { UnregisterEventHotKey(referencia) }
        if let manejador { RemoveEventHandler(manejador) }
    }
}
