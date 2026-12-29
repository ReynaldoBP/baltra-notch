// Dibuja las imágenes del paso a paso de instalación. Uso: swift scripts/pasos.swift
import AppKit
import SwiftUI

let icono = NSImage(contentsOfFile: "docs/icono.png")!
let azul = Color(red: 0.04, green: 0.48, blue: 1)
let tinta = Color(white: 0.12), gris = Color(white: 0.45)

func boton(_ t: String, fondo: Color = Color(white: 0.9), letra: Color = tinta) -> some View {
    Text(t).font(.system(size: 13, weight: .medium)).foregroundStyle(letra).padding(.horizontal, 16).frame(height: 30).background(Capsule().fill(fondo))
}
/// Marco rojo que señala dónde hay que tocar.
func senalar<V: View>(_ v: V) -> some View {
    v.padding(4).overlay(Capsule().strokeBorder(.red, lineWidth: 3))
}
func ventana<V: View>(_ titulo: String, ancho: CGFloat, @ViewBuilder _ contenido: () -> V) -> some View {
    VStack(spacing: 0) {
        ZStack {
            HStack(spacing: 7) { ForEach([Color.red, .yellow, .green], id: \.self) { Circle().fill($0).frame(width: 11, height: 11) }; Spacer() }
            Text(titulo).font(.system(size: 13, weight: .semibold)).foregroundStyle(tinta)
        }
        .padding(.horizontal, 12).frame(height: 34).background(Color(white: 0.93))
        contenido().padding(18)
    }
    .frame(width: ancho).background(.white).clipShape(RoundedRectangle(cornerRadius: 12)).compositingGroup().shadow(color: .black.opacity(0.25), radius: 10, y: 4)
}
func archivo(_ nombre: String, _ imagen: NSImage) -> some View {
    VStack(spacing: 6) {
        Image(nsImage: imagen).resizable().frame(width: 72, height: 72)
        Text(nombre).font(.system(size: 12)).foregroundStyle(tinta)
    }
}

@MainActor func guardar<V: View>(_ v: V, _ ruta: String, ancho: CGFloat = 520, alto: CGFloat = 260) {
    let r = ImageRenderer(content: v.frame(width: ancho, height: alto).background(Color(red: 0.93, green: 0.91, blue: 0.97)).environment(\.colorScheme, .light))
    r.scale = 2
    try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ruta))
}

MainActor.assumeIsolated { for en in [false, true] {
    func t(_ es: String, _ i: String) -> String { en ? i : es }
    let dir = "docs/imagenes/\(en ? "en" : "es")"

    guardar(ventana("Releases", ancho: 400) {
        VStack(alignment: .leading, spacing: 12) {
            Text("Baltra Notch 1.0.0").font(.system(size: 18, weight: .bold)).foregroundStyle(tinta)
            Text("Assets").font(.system(size: 13, weight: .semibold)).foregroundStyle(gris)
            senalar(HStack { Image(systemName: "shippingbox"); Text("BaltraNotch-1.0.0.dmg"); Spacer(); Image(systemName: "arrow.down.circle.fill") }
                .font(.system(size: 14, weight: .semibold)).foregroundStyle(azul).padding(.horizontal, 10).frame(height: 30))
        }.frame(maxWidth: .infinity, alignment: .leading)
    }, "\(dir)/paso-1.png")

    guardar(ventana("Baltra Notch", ancho: 400) {
        HStack(spacing: 34) {
            archivo("Baltra Notch", icono)
            Image(systemName: "arrow.right").font(.system(size: 34, weight: .bold)).foregroundStyle(.red)
            archivo(t("Aplicaciones", "Applications"), NSWorkspace.shared.icon(forFile: "/Applications"))
        }.padding(.vertical, 20)
    }, "\(dir)/paso-2.png")

    guardar(VStack(alignment: .leading, spacing: 8) {
        Image(nsImage: icono).resizable().frame(width: 44, height: 44)
        Text(t("No se abrió “Baltra Notch”", "“Baltra Notch” Not Opened")).font(.system(size: 14, weight: .bold))
        Text(t("Apple no pudo verificar que “Baltra Notch” no contenga software malicioso.", "Apple could not verify “Baltra Notch” is free of malware."))
            .font(.system(size: 12)).fixedSize(horizontal: false, vertical: true)
        boton(t("Mover al basurero", "Move to Trash"), fondo: azul, letra: .white).frame(maxWidth: .infinity)
        senalar(boton(t("Listo", "Done")).frame(maxWidth: .infinity))
    }.foregroundStyle(tinta).padding(16).frame(width: 260).background(RoundedRectangle(cornerRadius: 18).fill(.white)).compositingGroup().shadow(color: .black.opacity(0.25), radius: 10, y: 4), "\(dir)/paso-3.png")

    // La pantalla de Ajustes del Sistema, con el botón que hay que pulsar.
    let menu = [("gear", "General", "General"), ("circle.lefthalf.filled", "Apariencia", "Appearance"), ("figure.arms.open", "Accesibilidad", "Accessibility"), ("hand.raised.fill", "Privacidad y seguridad", "Privacy & Security")]
    guardar(HStack(spacing: 0) {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 7) { ForEach([Color.red, .yellow, .green], id: \.self) { Circle().fill($0).frame(width: 11, height: 11) } }.padding(.bottom, 14)
            ForEach(0..<menu.count, id: \.self) { i in
                HStack(spacing: 7) { Image(systemName: menu[i].0).frame(width: 18); Text(t(menu[i].1, menu[i].2)).lineLimit(1) }
                    .font(.system(size: 12, weight: .medium)).foregroundStyle(i == 3 ? .white : tinta)
                    .padding(.horizontal, 8).frame(maxWidth: .infinity, alignment: .leading).frame(height: 28)
                    .background(RoundedRectangle(cornerRadius: 7).fill(i == 3 ? azul : .clear))
            }
            Spacer()
        }
        .padding(12).frame(width: 200).background(Color(white: 0.92))
        VStack(alignment: .leading, spacing: 12) {
            Text(t("Privacidad y seguridad", "Privacy & Security")).font(.system(size: 17, weight: .bold)).foregroundStyle(tinta)
            Spacer(minLength: 0)
            Text(t("Seguridad", "Security")).font(.system(size: 14, weight: .bold)).foregroundStyle(tinta)
            VStack(alignment: .leading, spacing: 12) {
                HStack { Text(t("Permitir apps de", "Allow applications from")); Spacer(); Text(t("App Store y desarrolladores conocidos", "App Store & Known Developers")).foregroundStyle(gris) }
                Divider()
                Text(t("Se bloqueó “Baltra Notch” para proteger tu Mac.", "“Baltra Notch” was blocked to protect your Mac."))
                HStack { Spacer(); senalar(boton(t("Abrir de todos modos", "Open Anyway"), fondo: Color(white: 0.86)).fixedSize()) }
            }
            .font(.system(size: 12)).foregroundStyle(tinta).padding(14).background(RoundedRectangle(cornerRadius: 10).fill(Color(white: 0.955)))
        }
        .padding(18).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(.white)
    }
    .frame(width: 660, height: 330).clipShape(RoundedRectangle(cornerRadius: 14)).compositingGroup().shadow(color: .black.opacity(0.25), radius: 10, y: 4), "\(dir)/paso-4.png", ancho: 720, alto: 390)
} }
