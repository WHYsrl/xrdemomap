# VisionTacticalTable — prototipo nativo visionOS

Prototipo del **tavolo tattico XR** in Swift/SwiftUI/RealityKit con **mappe Apple reali** (MapKit).

## Cosa fa

- **Finestra di regia**: mappa Apple satellitare (`.imagery(elevation: .realistic)`) con area di interesse, unità, rotta e perimetro; picker delle città e toggle dei layer.
- **Volume "tavolo tattico"**: piano con imagery satellitare Apple Maps reale dell'area selezionata (via `MKMapSnapshotter`), sopra il quale si animano i layer tattici 3D (anello pulsante, unità con alone, rotta con marcatore mobile, perimetro rotante). Trascina per ruotare il tavolo.
- Le due scene sono sincronizzate sullo stesso modello di scenario.

## Requisiti e build

1. macOS con **Xcode 26** (SDK visionOS 26; funziona anche con la beta di visionOS 27).
2. Aprire `VisionTacticalTable.xcodeproj`, selezionare il team di firma.
3. Run su **Apple Vision Pro (simulatore)** o su device.
4. Nessuna API key: le mappe Apple sono incluse nella piattaforma.

## Nota importante su Apple Maps (stato luglio 2026)

Il nuovo **Flyover con Gaussian Splatting** annunciato a WWDC 2026 (visionOS 27) è disponibile **solo dentro l'app Mappe di Apple**: non esiste ancora un'API MapKit che esponga le città 3D volumetriche alle app di terze parti. Per le app, MapKit su visionOS rende mappe su superficie piana (finestra o volume), incluse imagery satellitari "realistic".

Di conseguenza questo prototipo usa il massimo oggi ottenibile con dati Apple: **snapshot satellitari reali come piano del tavolo**. Per la città 3D fotorealistica a volume (come nella demo WebXR già consegnata) le opzioni native sono:

- **Google Photorealistic 3D Tiles** in RealityKit (loader 3D Tiles custom o porting di Cesium Native) o via Unity PolySpatial + Cesium for Unity;
- tenere d'occhio l'apertura dell'API Flyover/splat: se Apple la esporrà a MapKit, questo progetto è già strutturato per sostituire il piano-mappa con il contenuto volumetrico.

## Struttura

```
VisionTacticalTable/
├─ VisionTacticalTableApp.swift   # entry point, scene window + volume
├─ ScenarioModel.swift            # stato condiviso (città, layer, unità, rotta)
├─ ControlPanelView.swift         # finestra regia con Map (MapKit SwiftUI)
├─ MapTextureLoader.swift         # MKMapSnapshotter → TextureResource
├─ TacticalVolumeView.swift       # volume RealityKit del tavolo
└─ TacticalEntities.swift         # layer tattici 3D + animazioni
```

## Prossimi passi suggeriti

1. Test su device e rifinitura scala/altezza tavolo.
2. Estrusione edifici: i footprint OSM possono dare volumetria "low-poly" sopra l'imagery Apple.
3. ImmersiveSpace per la modalità a scala reale.
4. SharePlay/GroupActivities per la vista condivisa visore + tavolo fisico dello stand.
