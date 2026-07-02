//
//  ScenarioModel.swift
//  Stato condiviso tra la finestra di regia (MapKit) e il volume (RealityKit).
//

import Foundation
import CoreLocation
import Observation

// MARK: - Dati

struct City: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    /// Lato dell'area inquadrata, in metri (usato sia dalla mappa sia dal tavolo).
    let spanMeters: CLLocationDistance

    static func == (lhs: City, rhs: City) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct TacticalUnit: Identifiable {
    let id = UUID()
    let callsign: String
    /// Offset normalizzato rispetto al centro area: -0.5 … +0.5 su X (est) e Z (sud).
    let offset: SIMD2<Float>
    let hostile: Bool
}

// MARK: - Modello osservabile

@Observable
@MainActor
final class ScenarioModel {

    // Aree operative predefinite
    let cities: [City] = [
        City(name: "Roma — Colosseo",  coordinate: .init(latitude: 41.8902, longitude: 12.4922),  spanMeters: 2200),
        City(name: "Milano — Duomo",   coordinate: .init(latitude: 45.4641, longitude: 9.1900),   spanMeters: 2200),
        City(name: "Roma — Vaticano",  coordinate: .init(latitude: 41.9022, longitude: 12.4539),  spanMeters: 2200),
        City(name: "New York — Midtown", coordinate: .init(latitude: 40.7484, longitude: -73.9857), spanMeters: 3000),
        City(name: "Dubai — Downtown", coordinate: .init(latitude: 25.1972, longitude: 55.2744),  spanMeters: 3200),
    ]

    var selectedCity: City

    // Layer tattici
    var showAreaOfInterest = true
    var showUnits = true
    var showRoute = true
    var showPerimeter = true

    // Unità dello scenario (posizioni relative all'area)
    let units: [TacticalUnit] = [
        TacticalUnit(callsign: "ALFA",    offset: [ 0.19, -0.12], hostile: false),
        TacticalUnit(callsign: "BRAVO",   offset: [-0.17, -0.19], hostile: false),
        TacticalUnit(callsign: "CHARLIE", offset: [ 0.11,  0.22], hostile: false),
        TacticalUnit(callsign: "X-RAY",   offset: [-0.24,  0.08], hostile: true),
        TacticalUnit(callsign: "YANKEE",  offset: [ 0.29,  0.15], hostile: true),
    ]

    // Waypoint della rotta di intervento (offset normalizzati)
    let route: [SIMD2<Float>] = [
        [-0.42,  0.32], [-0.28,  0.16], [-0.12,  0.06], [0, 0],
    ]

    init() {
        selectedCity = cities[0]
    }

    /// Converte un offset normalizzato in coordinate geografiche
    /// (per mostrare le stesse unità sulla mappa MapKit).
    func coordinate(for offset: SIMD2<Float>) -> CLLocationCoordinate2D {
        let c = selectedCity.coordinate
        let metersX = Double(offset.x) * selectedCity.spanMeters
        let metersZ = Double(offset.y) * selectedCity.spanMeters
        let dLat = -metersZ / 111_320.0
        let dLon = metersX / (111_320.0 * cos(c.latitude * .pi / 180))
        return .init(latitude: c.latitude + dLat, longitude: c.longitude + dLon)
    }
}
