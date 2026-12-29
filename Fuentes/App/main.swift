import AppKit

let app = NSApplication.shared

// `--idioma es|en` fuerza el idioma, para generar las imágenes del README.
if let i = CommandLine.arguments.firstIndex(of: "--idioma"), CommandLine.arguments.count > i + 1 {
    Idioma.ingles = CommandLine.arguments[i + 1] == "en"
}

// Modo de desarrollo: `BaltraNotch --captura <carpeta>` guarda una imagen de cada estado y termina.
if let i = CommandLine.arguments.firstIndex(of: "--captura"), CommandLine.arguments.count > i + 1 {
    MainActor.assumeIsolated {
        Captura.guardar(en: URL(fileURLWithPath: CommandLine.arguments[i + 1]))
    }
    exit(0)
}

// `BaltraNotch --gif <archivo>` crea la animación del README, con datos inventados.
if let i = CommandLine.arguments.firstIndex(of: "--gif"), CommandLine.arguments.count > i + 1 {
    MainActor.assumeIsolated {
        Captura.animacion(en: URL(fileURLWithPath: CommandLine.arguments[i + 1]))
    }
    exit(0)
}

// `BaltraNotch --inicio si|no|estado` cambia o consulta la apertura automática y termina.
if let i = CommandLine.arguments.firstIndex(of: "--inicio"), CommandLine.arguments.count > i + 1 {
    let o = CommandLine.arguments[i + 1]
    if o == "si" || o == "no" { InicioAutomatico.cambiar(o == "si") }
    print("abrir al encender:", InicioAutomatico.descripcion)
    exit(0)
}

let controlador = Controlador()
app.delegate = controlador
app.setActivationPolicy(.accessory)
app.run()
