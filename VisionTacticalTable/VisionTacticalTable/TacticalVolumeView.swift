//
//  TacticalVolumeView.swift
//  Il tavolo tattico: volume RealityKit con mappa satellitare Apple
//  come piano e layer tattici 3D animati sopra.
//

import SwiftUI
import RealityKit

struct TacticalVolumeView: View {

    @Environment(ScenarioModel.self) private var model

    /// Lato del tavolo in metri (spazio del volume).
    private let tableSize: Float = 1.1

    @State private var root = Entity()
    @State private var mapPlane = ModelEntity()
    @State private var layers: [String: Entity] = [:]
    @State private var animTask: Task<Void, Never>? = nil
    @State private var baseYaw: Float = 0

    var body: some View {
        RealityView { content in
            buildScene()
            content.add(root)
            await reloadMapTexture()
            startAnimation()
        } update: { _ in
            layers["aoi"]?.isEnabled = model.showAreaOfInterest
            layers["units"]?.isEnabled = model.showUnits
            layers["route"]?.isEnabled = model.showRoute
            layers["perimeter"]?.isEnabled = model.showPerimeter
        }
        .gesture(
            DragGesture()
                .targetedToAnyEntity()
                .onChanged { value in
                    let yaw = baseYaw + Float(value.translation.width) * 0.005
                    root.transform.rotation = simd_quatf(angle: yaw, axis: [0, 1, 0])
                }
                .onEnded { value in
                    baseYaw += Float(value.translation.width) * 0.005
                }
        )
        .onChange(of: model.selectedCity) {
            Task { await reloadMapTexture() }
        }
        .onDisappear { animTask?.cancel() }
    }

    // MARK: - Costruzione scena

    private func buildScene() {
        root.children.removeAll()
        root.position = [0, -0.35, 0]   // centro volume → piano tavolo in basso

        // Base del tavolo
        let base = ModelEntity(
            mesh: .generateBox(width: tableSize + 0.08, height: 0.04,
                               depth: tableSize + 0.08, cornerRadius: 0.02),
            materials: [SimpleMaterial(color: UIColor(white: 0.10, alpha: 1), isMetallic: true)])
        base.position.y = -0.025
        base.components.set(InputTargetComponent())
        base.components.set(CollisionComponent(shapes: [
            .generateBox(width: tableSize + 0.08, height: 0.1, depth: tableSize + 0.08)
        ]))
        root.addChild(base)

        // Piano mappa (texture caricata async)
        mapPlane = ModelEntity(
            mesh: .generatePlane(width: tableSize, depth: tableSize),
            materials: [SimpleMaterial(color: .darkGray, isMetallic: false)])
        mapPlane.position.y = 0.001
        root.addChild(mapPlane)

        // Layer tattici
        let aoi = TacticalEntities.areaOfInterest()
        let units = TacticalEntities.units(model.units, tableSize: tableSize)
        let route = TacticalEntities.route(model.route, tableSize: tableSize)
        let perimeter = TacticalEntities.perimeter(radius: tableSize * 0.38)

        layers = ["aoi": aoi, "units": units, "route": route, "perimeter": perimeter]
        layers.values.forEach { root.addChild($0) }
    }

    // MARK: - Texture mappa Apple

    private func reloadMapTexture() async {
        do {
            let texture = try await MapTextureLoader.texture(for: model.selectedCity)
            var material = UnlitMaterial()
            material.color = .init(texture: .init(texture))
            mapPlane.model?.materials = [material]
        } catch {
            print("Snapshot Apple Maps non disponibile: \(error)")
        }
    }

    // MARK: - Animazioni (pulsazioni, rotta, alone unità)

    private func startAnimation() {
        animTask?.cancel()
        animTask = Task { @MainActor in
            var t: Float = 0
            while !Task.isCancelled {
                t += 1.0 / 60.0
                TacticalEntities.animate(layers: layers, time: t)
                try? await Task.sleep(nanoseconds: 16_000_000)
            }
        }
    }
}

#Preview(windowStyle: .volumetric) {
    TacticalVolumeView()
        .environment(ScenarioModel())
}
