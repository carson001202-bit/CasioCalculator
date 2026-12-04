import Foundation

/// Built-in scientific constants (matching Casio fx-991EX)
struct ScientificConstant: Identifiable {
    let id: String
    let name: String
    let symbol: String
    let value: Double
    let unit: String
    let category: Category

    enum Category: String, CaseIterable {
        case universal = "Universal"
        case electromagnetic = "Electromagnetic"
        case atomic = "Atomic & Nuclear"
        case physico = "Physico-Chemical"
        case adopted = "Adopted Values"
    }
}

extension ScientificConstant {
    static let all: [ScientificConstant] = [
        // Universal
        ScientificConstant(id: "c", name: "Speed of light in vacuum", symbol: "c", value: 2.99792458e8, unit: "m/s", category: .universal),
        ScientificConstant(id: "G", name: "Newtonian constant of gravitation", symbol: "G", value: 6.67430e-11, unit: "m³/(kg·s²)", category: .universal),
        ScientificConstant(id: "h", name: "Planck constant", symbol: "h", value: 6.62607015e-34, unit: "J·s", category: .universal),
        ScientificConstant(id: "hbar", name: "Reduced Planck constant", symbol: "ℏ", value: 1.054571817e-34, unit: "J·s", category: .universal),

        // Electromagnetic
        ScientificConstant(id: "e", name: "Elementary charge", symbol: "e", value: 1.602176634e-19, unit: "C", category: .electromagnetic),
        ScientificConstant(id: "mu0", name: "Vacuum magnetic permeability", symbol: "μ₀", value: 1.25663706212e-6, unit: "N/A²", category: .electromagnetic),
        ScientificConstant(id: "eps0", name: "Vacuum electric permittivity", symbol: "ε₀", value: 8.8541878128e-12, unit: "F/m", category: .electromagnetic),
        ScientificConstant(id: "ke", name: "Coulomb constant", symbol: "kₑ", value: 8.9875517923e9, unit: "N·m²/C²", category: .electromagnetic),

        // Atomic & Nuclear
        ScientificConstant(id: "me", name: "Electron mass", symbol: "mₑ", value: 9.1093837015e-31, unit: "kg", category: .atomic),
        ScientificConstant(id: "mp", name: "Proton mass", symbol: "mₚ", value: 1.67262192369e-27, unit: "kg", category: .atomic),
        ScientificConstant(id: "mn", name: "Neutron mass", symbol: "mₙ", value: 1.67492749804e-27, unit: "kg", category: .atomic),
        ScientificConstant(id: "a0", name: "Bohr radius", symbol: "a₀", value: 5.29177210903e-11, unit: "m", category: .atomic),
        ScientificConstant(id: "Rinf", name: "Rydberg constant", symbol: "R∞", value: 1.0973731568160e7, unit: "1/m", category: .atomic),

        // Physico-Chemical
        ScientificConstant(id: "Na", name: "Avogadro constant", symbol: "Nₐ", value: 6.02214076e23, unit: "1/mol", category: .physico),
        ScientificConstant(id: "kB", name: "Boltzmann constant", symbol: "kB", value: 1.380649e-23, unit: "J/K", category: .physico),
        ScientificConstant(id: "R", name: "Molar gas constant", symbol: "R", value: 8.314462618, unit: "J/(mol·K)", category: .physico),
        ScientificConstant(id: "F", name: "Faraday constant", symbol: "F", value: 96485.33212, unit: "C/mol", category: .physico),
        ScientificConstant(id: "sigma", name: "Stefan-Boltzmann constant", symbol: "σ", value: 5.670374419e-8, unit: "W/(m²·K⁴)", category: .physico),

        // Adopted values
        ScientificConstant(id: "g", name: "Standard gravity", symbol: "g", value: 9.80665, unit: "m/s²", category: .adopted),
        ScientificConstant(id: "atm", name: "Standard atmosphere", symbol: "atm", value: 101325.0, unit: "Pa", category: .adopted),
        ScientificConstant(id: "eV", name: "Electron volt", symbol: "eV", value: 1.602176634e-19, unit: "J", category: .adopted),
    ]

    static func find(_ id: String) -> ScientificConstant? {
        all.first { $0.id == id }
    }
}
