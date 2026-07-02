//
//  ControlPanelView.swift
//  Finestra di regia: mappa Apple (MapKit SwiftUI) + controlli scenario.
//
//  Nota: su visionOS MapKit rende la mappa su superficie piana (finestra).
//  L'imagery satellitare con "realistic elevation" è il massimo livello di
//  dettaglio Apple Maps oggi esposto alle app di terze parti.
//

import SwiftUI
import MapKit

struct ControlPanelView: View {

    @Environment(ScenarioModel.self) private var model
    @Environment(\.openWindow) private var openWindow

    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        @Bindable var model = model

        VStack(spacing: 0) {

            // ---- mappa Apple ----
            Map(position: $cameraPosition) {
                if model.showUnits {
                    ForEach(model.units) { unit in
                        Annotation(unit.callsign, coordinate: model.coordinate(for: unit.offset)) {
                            Image(systemName: unit.hostile ? "triangle.fill" : "shield.fill")
                                .foregroundStyle(unit.hostile ? .red : .cyan)
                                .padding(6)
                                .background(.black.opacity(0.55), in: .circle)
                        }
                    }
                }
                if model.showAreaOfInterest {
                    MapCircle(center: model.selectedCity.coordinate,
                              radius: model.selectedCity.spanMeters * 0.12)
                        .foregroundStyle(.green.opacity(0.18))
                        .stroke(.green, lineWidth: 2)
                }
                if model.showPerimeter {
                    MapCircle(center: model.selectedCity.coordinate,
                              radius: model.selectedCity.spanMeters * 0.38)
                        .foregroundStyle(.clear)
                        .stroke(.red, style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                }
                if model.showRoute {
                    MapPolyline(coordinates: model.route.map { model.coordinate(for: $0) })
                        .stroke(.yellow, lineWidth: 3)
                }
            }
            .mapStyle(.imagery(elevation: .realistic))
            .frame(minHeight: 380)

            // ---- controlli ----
            Form {
                Section("Area operativa") {
                    Picker("Città", selection: $model.selectedCity) {
                        ForEach(model.cities) { Text($0.name).tag($0) }
                    }
                }
                Section("Layer tattici") {
                    Toggle("Area di interesse", isOn: $model.showAreaOfInterest)
                    Toggle("Unità operative", isOn: $model.showUnits)
                    Toggle("Rotta di intervento", isOn: $model.showRoute)
                    Toggle("Perimetro di sicurezza", isOn: $model.showPerimeter)
                }
                Section {
                    Button {
                        openWindow(id: "table")
                    } label: {
                        Label("Apri tavolo tattico 3D", systemImage: "cube.transparent")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .navigationTitle("XR Tactical Table")
        .onChange(of: model.selectedCity, initial: true) {
            cameraPosition = .region(MKCoordinateRegion(
                center: model.selectedCity.coordinate,
                latitudinalMeters: model.selectedCity.spanMeters,
                longitudinalMeters: model.selectedCity.spanMeters))
        }
    }
}

#Preview(windowStyle: .automatic) {
    ControlPanelView()
        .environment(ScenarioModel())
}
