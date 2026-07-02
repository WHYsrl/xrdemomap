# XR Tactical Table — demo mappe 3D per fiere ed eventi

Scenario operativo immersivo su mappe 3D reali, fruibile con visore XR (Apple Vision Pro / Meta Quest 3) e tavolo interattivo.

## Contenuto del repository

| Cartella / file | Descrizione |
|---|---|
| `demo-xr-tactical/` | **Demo WebXR funzionante** — three.js + 3DTilesRendererJS, città fotorealistiche Google (Roma, Milano, NY, Dubai), 4 layer tattici animati, modalità VR "tavolo tattico". Richiede API key Google Maps Platform (Map Tiles API). |
| `VisionTacticalTable/` | **Prototipo nativo visionOS** — Swift/SwiftUI/RealityKit, Xcode 26. Finestra di regia MapKit + volume con tavolo tattico su imagery satellitare Apple. Nessuna API key. |
| `UnityTacticalTable/` | **Scaffold Unity + Cesium for Unity + PolySpatial** — città 3D fotorealistica Google volumetrica su Vision Pro (e Quest 3 dalla stessa codebase). Strada di produzione. |
| `XR-Tactical-Table_Studio-di-fattibilita.docx` | Studio di fattibilità: architettura, costi API, licenze, confronto visori, rischi, roadmap. |
| `mockup/` | Mockup concept (stand fieristico e vista dal visore). |
| `TavoloTattico*.jpg` | Foto di ispirazione originali. |

## Quick start (demo WebXR)

1. Ottieni una API key Google Maps Platform con **Map Tiles API** abilitata (free tier: 1.000 sessioni/mese).
2. Apri `demo-xr-tactical/index.html` in Chrome/Edge e inserisci la chiave.
3. Per i visori: servi la cartella via HTTPS (`npx serve`) e apri l'URL nel browser del visore → **ENTER VR**.

## Nota chiave sulle piattaforme (luglio 2026)

Il nuovo Flyover di Apple Maps con Gaussian Splatting (visionOS 27) non è esposto alle app di terze parti: per la città 3D fotorealistica in-app la fonte è **Google Photorealistic 3D Tiles** (attribuzione obbligatoria, no cache offline). Dettagli nello studio di fattibilità.

---
© WHY srl — prototipo interno. Dati mappa: Google / Apple, secondo i rispettivi ToS.
