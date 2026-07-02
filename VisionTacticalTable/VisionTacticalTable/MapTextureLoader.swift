//
//  MapTextureLoader.swift
//  Genera la texture del tavolo tattico con MKMapSnapshotter:
//  imagery satellitare Apple Maps reale dell'area selezionata.
//

import MapKit
import RealityKit
import UIKit

enum MapTextureError: Error {
    case noImage
}

enum MapTextureLoader {

    /// Scarica uno snapshot satellitare Apple Maps dell'area della città
    /// e lo converte in TextureResource per RealityKit.
    static func texture(for city: City, pixels: CGFloat = 1536) async throws -> TextureResource {
        let options = MKMapSnapshotter.Options()
        options.region = MKCoordinateRegion(
            center: city.coordinate,
            latitudinalMeters: city.spanMeters,
            longitudinalMeters: city.spanMeters)
        options.preferredConfiguration = MKImageryMapConfiguration(elevationStyle: .realistic)
        options.size = CGSize(width: pixels, height: pixels)

        let snapshot = try await MKMapSnapshotter(options: options).start()
        guard let cgImage = snapshot.image.cgImage else {
            throw MapTextureError.noImage
        }
        return try await TextureResource(
            image: cgImage,
            options: .init(semantic: .color))
    }
}
