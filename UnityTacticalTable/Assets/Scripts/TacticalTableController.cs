// TacticalTableController.cs
// Cuore del prototipo: crea il tileset Google Photorealistic 3D Tiles
// (via Cesium for Unity) e lo presenta in miniatura sul "tavolo tattico".
//
// Setup in scena (vedi README):
//   TableRoot (questo script)
//   └─ CesiumGeoreference (+ questo ne pilota origine e scala)
//      └─ Cesium3DTileset
//   └─ TacticalLayers (layer animati)

using CesiumForUnity;
using UnityEngine;

public class TacticalTableController : MonoBehaviour
{
    [Header("Google Maps Platform")]
    [Tooltip("API key con Map Tiles API abilitata")]
    public string googleApiKey = "INSERISCI_LA_TUA_API_KEY";

    [Header("Riferimenti scena")]
    public CesiumGeoreference georeference;
    public Cesium3DTileset tileset;
    public TacticalLayers layers;

    [Header("Tavolo")]
    [Tooltip("Metri di città rappresentati sul tavolo")]
    public float citySpanMeters = 2200f;
    [Tooltip("Lato del tavolo in metri reali")]
    public float tableSizeMeters = 1.1f;

    [Header("Città (indice iniziale 0)")]
    public CityPreset[] cities =
    {
        new CityPreset { name = "Roma — Colosseo",    latitude = 41.8902, longitude = 12.4922,  height = 50 },
        new CityPreset { name = "Milano — Duomo",     latitude = 45.4641, longitude = 9.1900,   height = 130 },
        new CityPreset { name = "Roma — Vaticano",    latitude = 41.9022, longitude = 12.4539,  height = 50 },
        new CityPreset { name = "New York — Midtown", latitude = 40.7484, longitude = -73.9857, height = 20 },
        new CityPreset { name = "Dubai — Downtown",   latitude = 25.1972, longitude = 55.2744,  height = 10 },
    };

    int _cityIndex;

    [System.Serializable]
    public struct CityPreset
    {
        public string name;
        public double latitude;
        public double longitude;
        public double height;
    }

    void Start()
    {
        // Scala plastico: citySpanMeters di mondo reale → tableSizeMeters sul tavolo
        float scale = tableSizeMeters / citySpanMeters;
        georeference.transform.localScale = Vector3.one * scale;

        // Streaming diretto dei tile Google (senza passare da Cesium ion)
        tileset.tilesetSource = CesiumDataSource.FromUrl;
        tileset.url = $"https://tile.googleapis.com/v1/3dtiles/root.json?key={googleApiKey}";
        tileset.showCreditsOnScreen = true;          // attribuzione obbligatoria (ToS Google)
        tileset.maximumScreenSpaceError = 24f;       // dettaglio adeguato alla scala plastico

        ApplyCity(0);
    }

    public void NextCity() => ApplyCity((_cityIndex + 1) % cities.Length);

    public void ApplyCity(int index)
    {
        _cityIndex = index;
        var c = cities[index];
        georeference.SetOriginLongitudeLatitudeHeight(c.longitude, c.latitude, c.height);

        if (layers != null)
            layers.Rebuild(tableSizeMeters);

        Debug.Log($"[TacticalTable] Area operativa: {c.name}");
    }
}
