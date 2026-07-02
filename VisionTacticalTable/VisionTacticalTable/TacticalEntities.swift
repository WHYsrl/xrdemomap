//
//  TacticalEntities.swift
//  Fabbrica dei layer tattici 3D e delle loro animazioni.
//

import RealityKit
import UIKit

enum TacticalEntities {

    // MARK: Colori

    private static let green  = UIColor(red: 0.22, green: 0.91, blue: 0.63, alpha: 1)
    private static let cyan   = UIColor(red: 0.23, green: 0.66, blue: 1.00, alpha: 1)
    private static let red    = UIColor(red: 1.00, green: 0.30, blue: 0.37, alpha: 1)
    private static let yellow = UIColor(red: 1.00, green: 0.82, blue: 0.23, alpha: 1)

    private static func glow(_ color: UIColor, opacity: Float = 1) -> UnlitMaterial {
        var m = UnlitMaterial(color: color)
        m.blending = .transparent(opacity: .init(floatLiteral: opacity))
        return m
    }

    // MARK: Area di interesse — anello pulsante + fascio verticale

    static func areaOfInterest() -> Entity {
        let group = Entity()
        group.name = "aoi"

        let ring = ModelEntity(
            mesh: .generateCylinder(height: 0.002, radius: 0.13),
            materials: [glow(green, opacity: 0.7)])
        ring.name = "ring"
        ring.position.y = 0.004
        group.addChild(ring)

        let beam = ModelEntity(
            mesh: .generateCylinder(height: 0.35, radius: 0.004),
            materials: [glow(green, opacity: 0.35)])
        beam.position.y = 0.175
        group.addChild(beam)

        return group
    }

    // MARK: Unità — coni con alone pulsante

    static func units(_ units: [TacticalUnit], tableSize: Float) -> Entity {
        let group = Entity()
        group.name = "units"

        for unit in units {
            let holder = Entity()
            holder.name = "unit"

            let color = unit.hostile ? red : cyan
            let cone = ModelEntity(
                mesh: .generateCone(height: 0.05, radius: 0.016),
                materials: [glow(color)])
            cone.name = "cone"
            cone.orientation = simd_quatf(angle: .pi, axis: [1, 0, 0]) // punta in giù
            cone.position.y = 0.07
            holder.addChild(cone)

            let halo = ModelEntity(
                mesh: .generateCylinder(height: 0.001, radius: 0.03),
                materials: [glow(color, opacity: 0.5)])
            halo.name = "halo"
            halo.position.y = 0.003
            holder.addChild(halo)

            holder.position = [unit.offset.x * tableSize, 0, unit.offset.y * tableSize]
            group.addChild(holder)
        }
        return group
    }

    // MARK: Rotta — sfere lungo i waypoint + marcatore mobile

    static func route(_ waypoints: [SIMD2<Float>], tableSize: Float) -> Entity {
        let group = Entity()
        group.name = "route"

        let pts = waypoints.map { SIMD3<Float>($0.x * tableSize, 0.012, $0.y * tableSize) }

        // punti fissi lungo i segmenti
        for i in 0..<(pts.count - 1) {
            let a = pts[i], b = pts[i + 1]
            let steps = 8
            for s in 0...steps {
                let p = mix(a, b, t: Float(s) / Float(steps))
                let dot = ModelEntity(
                    mesh: .generateSphere(radius: 0.004),
                    materials: [glow(yellow, opacity: 0.85)])
                dot.position = p
                group.addChild(dot)
            }
        }

        // marcatore animato
        let mover = ModelEntity(
            mesh: .generateSphere(radius: 0.012),
            materials: [glow(yellow)])
        mover.name = "mover"
        group.addChild(mover)
        group.components.set(RoutePathComponent(points: pts))

        return group
    }

    // MARK: Perimetro — corona di segmenti rotante

    static func perimeter(radius: Float) -> Entity {
        let group = Entity()
        group.name = "perimeter"

        let spinner = Entity()
        spinner.name = "spinner"
        let segments = 36
        for i in 0..<segments where i.isMultiple(of: 2) {
            let angle = Float(i) / Float(segments) * 2 * .pi
            let dash = ModelEntity(
                mesh: .generateBox(width: 0.035, height: 0.002, depth: 0.006),
                materials: [glow(red, opacity: 0.85)])
            dash.position = [cos(angle) * radius, 0.006, sin(angle) * radius]
            dash.orientation = simd_quatf(angle: -angle + .pi / 2, axis: [0, 1, 0])
            spinner.addChild(dash)
        }
        group.addChild(spinner)
        return group
    }

    // MARK: Animazione per-frame

    static func animate(layers: [String: Entity], time t: Float) {

        if let aoi = layers["aoi"], aoi.isEnabled,
           let ring = aoi.findEntity(named: "ring") {
            let s = 1 + sin(t * 2.2) * 0.12
            ring.transform.scale = [s, 1, s]
        }

        if let units = layers["units"], units.isEnabled {
            for (i, holder) in units.children.enumerated() {
                if let cone = holder.findEntity(named: "cone") {
                    cone.position.y = 0.07 + sin(t * 3 + Float(i)) * 0.008
                }
                if let halo = holder.findEntity(named: "halo") {
                    let phase = (t * 0.8 + Float(i) * 0.2).truncatingRemainder(dividingBy: 1)
                    let s = 1 + phase * 1.4
                    halo.transform.scale = [s, 1, s]
                }
            }
        }

        if let route = layers["route"], route.isEnabled,
           let path = route.components[RoutePathComponent.self],
           let mover = route.findEntity(named: "mover") {
            mover.position = path.position(at: (t * 0.12).truncatingRemainder(dividingBy: 1))
        }

        if let perimeter = layers["perimeter"], perimeter.isEnabled,
           let spinner = perimeter.findEntity(named: "spinner") {
            spinner.transform.rotation = simd_quatf(angle: t * 0.15, axis: [0, 1, 0])
        }
    }
}

// MARK: - Componente rotta

struct RoutePathComponent: Component {
    let points: [SIMD3<Float>]

    /// Posizione interpolata lungo la polilinea, u ∈ 0…1.
    func position(at u: Float) -> SIMD3<Float> {
        guard points.count > 1 else { return points.first ?? .zero }
        let segCount = Float(points.count - 1)
        let scaled = u * segCount
        let i = min(Int(scaled), points.count - 2)
        let frac = scaled - Float(i)
        return mix(points[i], points[i + 1], t: frac)
    }
}
