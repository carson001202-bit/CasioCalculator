import Foundation

/// Metric / unit conversion pairs (matching Casio fx-991)
struct UnitConversion: Identifiable {
    let id: String
    let from: String
    let to: String
    let factor: Double
    let category: Category

    enum Category: String, CaseIterable {
        case length = "Length"
        case area = "Area"
        case volume = "Volume"
        case mass = "Mass"
        case velocity = "Velocity"
        case pressure = "Pressure"
        case energy = "Energy"
        case temperature = "Temperature"
        case time = "Time"
    }

    /// Convert a value forward (from → to)
    func convert(_ value: Double) -> Double {
        if id.hasPrefix("temp_") {
            return convertTemperature(value, forward: true)
        }
        return value * factor
    }

    /// Convert a value backward (to → from)
    func inverse(_ value: Double) -> Double {
        if id.hasPrefix("temp_") {
            return convertTemperature(value, forward: false)
        }
        return value / factor
    }

    private func convertTemperature(_ value: Double, forward: Bool) -> Double {
        switch id {
        case "temp_cf":
            return forward ? value * 9.0 / 5.0 + 32.0 : (value - 32.0) * 5.0 / 9.0
        case "temp_ck":
            return forward ? value + 273.15 : value - 273.15
        case "temp_fk":
            return forward ? (value - 32.0) * 5.0 / 9.0 + 273.15 : (value - 273.15) * 9.0 / 5.0 + 32.0
        default: return value
        }
    }
}

extension UnitConversion {
    static let all: [UnitConversion] = [
        // Length
        UnitConversion(id: "in_cm", from: "in", to: "cm", factor: 2.54, category: .length),
        UnitConversion(id: "ft_m", from: "ft", to: "m", factor: 0.3048, category: .length),
        UnitConversion(id: "yd_m", from: "yd", to: "m", factor: 0.9144, category: .length),
        UnitConversion(id: "mi_km", from: "mile", to: "km", factor: 1.609344, category: .length),
        UnitConversion(id: "nm_m", from: "n mile", to: "m", factor: 1852.0, category: .length),

        // Area
        UnitConversion(id: "acre_m2", from: "acre", to: "m²", factor: 4046.8564224, category: .area),

        // Volume
        UnitConversion(id: "gal_L", from: "gal(US)", to: "L", factor: 3.785411784, category: .volume),
        UnitConversion(id: "galUK_L", from: "gal(UK)", to: "L", factor: 4.54609, category: .volume),

        // Mass
        UnitConversion(id: "oz_g", from: "oz", to: "g", factor: 28.349523125, category: .mass),
        UnitConversion(id: "lb_kg", from: "lb", to: "kg", factor: 0.45359237, category: .mass),

        // Velocity
        UnitConversion(id: "kmh_ms", from: "km/h", to: "m/s", factor: 1.0 / 3.6, category: .velocity),

        // Pressure
        UnitConversion(id: "atm_Pa", from: "atm", to: "Pa", factor: 101325.0, category: .pressure),
        UnitConversion(id: "mmHg_Pa", from: "mmHg", to: "Pa", factor: 133.322, category: .pressure),

        // Energy
        UnitConversion(id: "cal_J", from: "cal", to: "J", factor: 4.1868, category: .energy),
        UnitConversion(id: "eV_J", from: "eV", to: "J", factor: 1.602176634e-19, category: .energy),
        UnitConversion(id: "hp_W", from: "HP", to: "W", factor: 745.69987, category: .energy),

        // Temperature (special handling)
        UnitConversion(id: "temp_cf", from: "°C", to: "°F", factor: 0, category: .temperature),
        UnitConversion(id: "temp_ck", from: "°C", to: "K", factor: 0, category: .temperature),
        UnitConversion(id: "temp_fk", from: "°F", to: "K", factor: 0, category: .temperature),
    ]
}
