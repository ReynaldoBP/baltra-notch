import Foundation

/// Los textos de la app en español o en inglés, según el idioma de la Mac.
enum Idioma {
    static var ingles = !(Locale.preferredLanguages.first ?? "es").hasPrefix("es")
}

func tr(_ es: String, _ en: String) -> String { Idioma.ingles ? en : es }
