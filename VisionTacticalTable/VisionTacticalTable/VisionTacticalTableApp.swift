//
//  VisionTacticalTableApp.swift
//  XR Tactical Table — prototipo visionOS
//
//  Due scene:
//  • "control": finestra 2D con mappa Apple (MapKit) e regia dello scenario
//  • "table":   volume RealityKit con il tavolo tattico 3D
//

import SwiftUI
import RealityKit

@main
struct VisionTacticalTableApp: App {

    @State private var model = ScenarioModel()

    init() {
        RoutePathComponent.registerComponent()
    }

    var body: some Scene {

        WindowGroup(id: "control") {
            ControlPanelView()
                .environment(model)
        }
        .defaultSize(width: 640, height: 760)

        WindowGroup(id: "table") {
            TacticalVolumeView()
                .environment(model)
        }
        .windowStyle(.volumetric)
        .defaultSize(width: 1.3, height: 0.9, depth: 1.3, in: .meters)
    }
}
