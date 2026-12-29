import ServiceManagement

/// Abrir Baltra Notch al iniciar sesión. Se ve y se puede quitar en Configuración del Sistema → General → Ítems de inicio.
enum InicioAutomatico {
    static var activo: Bool { SMAppService.mainApp.status == .enabled }

    static var descripcion: String {
        switch SMAppService.mainApp.status {
        case .enabled: tr("activado", "on")
        case .requiresApproval: tr("falta aprobarlo en Configuración del Sistema", "needs approval in System Settings")
        case .notRegistered: tr("desactivado", "off")
        case .notFound: tr("no encontrado", "not found")
        @unknown default: tr("desconocido", "unknown")
        }
    }

    static func cambiar(_ activar: Bool) {
        do {
            if activar { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch { print("inicio automático:", error.localizedDescription) }
        if SMAppService.mainApp.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
    }
}
