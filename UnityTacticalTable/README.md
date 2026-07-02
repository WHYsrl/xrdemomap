# UnityTacticalTable — Vision Pro + Google Photorealistic 3D Tiles

Scaffold Unity per il tavolo tattico con **città 3D fotorealistica Google vera e volumetrica**, nativa su Apple Vision Pro via **PolySpatial**. È la strada di produzione indicata nello studio di fattibilità.

## Requisiti

- **Unity 6** (6000.0 LTS o successiva) con modulo **visionOS Build Support** — richiede licenza **Unity Pro/Enterprise** per il build device (il Play Mode in editor funziona anche con Personal).
- macOS + **Xcode 26** (SDK visionOS 26+).
- **API key Google Maps Platform** con Map Tiles API abilitata (la stessa della demo WebXR).
- Vision Pro o simulatore visionOS.

## Setup (≈20 minuti)

1. **Nuovo progetto** Unity 6, template **3D (URP)**, chiamalo `UnityTacticalTable`.
2. Chiudi Unity, copia dentro il progetto le cartelle di questo scaffold:
   - `Packages/manifest.json` (sovrascrivi — aggiunge Cesium e PolySpatial; se le versioni non risolvono, installa da Package Manager: registry `https://unity.pkg.cesium.com` → *Cesium for Unity*, e i pacchetti *PolySpatial*)
   - `Assets/Scripts/`
3. Riapri il progetto. In **Project Settings → XR Plug-in Management → visionOS** abilita **Apple visionOS** e imposta App Mode = **RealityKit with PolySpatial** (Mixed Reality).
4. **Scena** (gerarchia):
   ```
   VolumeCamera            (Volume Camera PolySpatial, Bounded, 1.3×1.0×1.3 m)
   TableRoot               (vuoto a y=0) ← TacticalTableController + TableInteraction
   ├─ CesiumGeoreference   (menu Cesium → Georeference)
   │  └─ Cesium3DTileset   (menu Cesium → Blank 3D Tileset)
   └─ TacticalLayers       (vuoto) ← TacticalLayers
   ```
5. Sul `TacticalTableController` collega i riferimenti (georeference, tileset, layers) e **incolla la API key Google**.
6. Aggiungi una **Volume Camera** (GameObject → PolySpatial → Volume Camera) con Bounded Window Configuration ~1.3 m e centrala su TableRoot.
7. Play in editor per la preview; **Build → visionOS** per il device.

## Cosa ottieni

- La città Google fotorealistica in scala plastico (~2,2 km su 1,1 m di tavolo) dentro un volume visionOS, orbitabile camminandoci intorno.
- Layer tattici animati (stessa semantica della demo WebXR e del prototipo Swift): area di interesse pulsante, unità amiche/ostili con alone, rotta con marcatore mobile, perimetro rotante.
- Pinch+drag per ruotare il tavolo, tap per cambiare città (5 preset).
- Attribuzione Google automatica (`showCreditsOnScreen`, richiesta dai ToS).

## Note tecniche

- **Scala**: il plastico si ottiene scalando il `CesiumGeoreference` (scale = lato tavolo / metri di città). Cesium calcola il LOD tenendo conto della scala; `maximumScreenSpaceError = 24` bilancia dettaglio e streaming a questa scala.
- **Streaming**: i tile arrivano da rete al device; in fiera vale la stessa raccomandazione dello studio (router 5G dedicato).
- **Quest 3**: lo stesso progetto builda anche per Android/OpenXR (Meta) — è il vantaggio della via Unity: una codebase, entrambi i visori.
- **Costi**: una "sessione" 3D Tiles per avvio/area; free tier 1.000/mese, poi ~6 USD/1.000.

## Struttura scaffold

```
UnityTacticalTable/
├─ Packages/manifest.json          # Cesium + PolySpatial + URP
└─ Assets/Scripts/
   ├─ TacticalTableController.cs   # tileset Google, georeference, scala, città
   ├─ TacticalLayers.cs            # layer tattici animati (primitive URP unlit)
   └─ TableInteraction.cs          # ruota tavolo / cambia città (PolySpatial touch)
```
