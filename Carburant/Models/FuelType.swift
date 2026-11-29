import Foundation

/// Carburants publiés par le flux officiel prix-carburants.
enum FuelType: String, CaseIterable, Identifiable, Codable, Hashable {
    case gazole
    case sp95
    case e10
    case sp98
    case e85
    case gplc

    var id: String { rawValue }

    /// Libellé affiché à l'utilisateur.
    var label: String {
        switch self {
        case .gazole: return "Gazole"
        case .sp95: return "SP95"
        case .e10: return "SP95-E10"
        case .sp98: return "SP98"
        case .e85: return "E85"
        case .gplc: return "GPLc"
        }
    }

    /// Nom utilisé par l'API dans `carburants_disponibles` / `carburants_indisponibles`.
    var apiName: String {
        switch self {
        case .gazole: return "Gazole"
        case .sp95: return "SP95"
        case .e10: return "E10"
        case .sp98: return "SP98"
        case .e85: return "E85"
        case .gplc: return "GPLc"
        }
    }

    /// Préfixe des champs `<prefixe>_prix` et `<prefixe>_maj` de l'API.
    var fieldPrefix: String { rawValue }

    init?(apiName: String) {
        guard let match = FuelType.allCases.first(where: {
            $0.apiName.caseInsensitiveCompare(apiName) == .orderedSame
        }) else { return nil }
        self = match
    }
}
