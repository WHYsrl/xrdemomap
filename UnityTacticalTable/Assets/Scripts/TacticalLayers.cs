// TacticalLayers.cs
// Layer tattici animati sopra il plastico: area di interesse, unità,
// rotta di intervento, perimetro di sicurezza. Solo primitive Unity,
// nessun asset esterno. Porting 1:1 della demo WebXR già validata.

using System.Collections.Generic;
using UnityEngine;

public class TacticalLayers : MonoBehaviour
{
    [Header("Visibilità layer")]
    public bool areaOfInterest = true;
    public bool units = true;
    public bool route = true;
    public bool perimeter = true;

    static readonly Color Green  = new Color(0.22f, 0.91f, 0.63f);
    static readonly Color Cyan   = new Color(0.23f, 0.66f, 1.00f);
    static readonly Color Red    = new Color(1.00f, 0.30f, 0.37f);
    static readonly Color Yellow = new Color(1.00f, 0.82f, 0.23f);

    // offset normalizzati (-0.5 … 0.5) — coerenti con gli altri prototipi
    static readonly Vector2[] FriendlyUnits = { new(0.19f, -0.12f), new(-0.17f, -0.19f), new(0.11f, 0.22f) };
    static readonly Vector2[] HostileUnits  = { new(-0.24f, 0.08f), new(0.29f, 0.15f) };
    static readonly Vector2[] RoutePoints   = { new(-0.42f, 0.32f), new(-0.28f, 0.16f), new(-0.12f, 0.06f), Vector2.zero };

    Transform _aoiRing, _spinner, _mover;
    readonly List<Transform> _cones = new();
    readonly List<Transform> _halos = new();
    readonly List<Vector3> _routeWorld = new();
    GameObject _aoiGroup, _unitsGroup, _routeGroup, _perimGroup;
    float _size = 1.1f;

    public void Rebuild(float tableSize)
    {
        _size = tableSize;
        foreach (Transform child in transform) Destroy(child.gameObject);
        _cones.Clear(); _halos.Clear(); _routeWorld.Clear();

        _aoiGroup   = BuildAreaOfInterest();
        _unitsGroup = BuildUnits();
        _routeGroup = BuildRoute();
        _perimGroup = BuildPerimeter();
    }

    void Update()
    {
        if (_aoiGroup)   _aoiGroup.SetActive(areaOfInterest);
        if (_unitsGroup) _unitsGroup.SetActive(units);
        if (_routeGroup) _routeGroup.SetActive(route);
        if (_perimGroup) _perimGroup.SetActive(perimeter);

        float t = Time.time;

        if (_aoiRing)
        {
            float s = 1f + Mathf.Sin(t * 2.2f) * 0.12f;
            _aoiRing.localScale = new Vector3(s, 1f, s) * 0.26f * _size;
        }

        for (int i = 0; i < _cones.Count; i++)
        {
            var p = _cones[i].localPosition;
            p.y = 0.07f * _size + Mathf.Sin(t * 3f + i) * 0.008f * _size;
            _cones[i].localPosition = p;

            float phase = (t * 0.8f + i * 0.2f) % 1f;
            float hs = (1f + phase * 1.4f) * 0.06f * _size;
            _halos[i].localScale = new Vector3(hs, 0.001f, hs);
        }

        if (_mover && _routeWorld.Count > 1)
            _mover.localPosition = SampleRoute((t * 0.12f) % 1f);

        if (_spinner)
            _spinner.localRotation = Quaternion.Euler(0f, t * 8.6f, 0f);
    }

    // ---------- costruzione ----------

    GameObject Group(string name)
    {
        var go = new GameObject(name);
        go.transform.SetParent(transform, false);
        return go;
    }

    static Material Unlit(Color c, float alpha = 1f)
    {
        var shader = Shader.Find("Universal Render Pipeline/Unlit");
        var m = new Material(shader) { color = new Color(c.r, c.g, c.b, alpha) };
        if (alpha < 1f)
        {
            m.SetFloat("_Surface", 1f);      // transparent
            m.SetFloat("_Blend", 0f);
            m.renderQueue = 3000;
        }
        return m;
    }

    GameObject Primitive(PrimitiveType type, Transform parent, Vector3 pos, Vector3 scale, Color color, float alpha = 1f)
    {
        var go = GameObject.CreatePrimitive(type);
        Destroy(go.GetComponent<Collider>());
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        go.transform.localScale = scale;
        go.GetComponent<Renderer>().material = Unlit(color, alpha);
        return go;
    }

    GameObject BuildAreaOfInterest()
    {
        var g = Group("AreaOfInterest");
        _aoiRing = Primitive(PrimitiveType.Cylinder, g.transform,
            new Vector3(0, 0.002f, 0), Vector3.one, Green, 0.7f).transform;
        _aoiRing.localScale = new Vector3(0.26f * _size, 0.001f, 0.26f * _size);
        Primitive(PrimitiveType.Cylinder, g.transform,
            new Vector3(0, 0.17f * _size, 0),
            new Vector3(0.008f * _size, 0.17f * _size, 0.008f * _size), Green, 0.35f);
        return g;
    }

    GameObject BuildUnits()
    {
        var g = Group("Units");
        void Add(Vector2 off, Color c)
        {
            var holder = new GameObject("Unit").transform;
            holder.SetParent(g.transform, false);
            holder.localPosition = new Vector3(off.x * _size, 0, off.y * _size);

            // "cono" via cilindro rastremato non disponibile tra le primitive:
            // capsula schiacciata come segnalino + alone a terra
            var marker = Primitive(PrimitiveType.Capsule, holder,
                new Vector3(0, 0.07f * _size, 0),
                new Vector3(0.03f * _size, 0.045f * _size, 0.03f * _size), c);
            var halo = Primitive(PrimitiveType.Cylinder, holder,
                new Vector3(0, 0.003f, 0),
                new Vector3(0.06f * _size, 0.001f, 0.06f * _size), c, 0.5f);

            _cones.Add(marker.transform);
            _halos.Add(halo.transform);
        }
        foreach (var u in FriendlyUnits) Add(u, Cyan);
        foreach (var u in HostileUnits)  Add(u, Red);
        return g;
    }

    GameObject BuildRoute()
    {
        var g = Group("Route");
        foreach (var wp in RoutePoints)
            _routeWorld.Add(new Vector3(wp.x * _size, 0.012f * _size, wp.y * _size));

        for (int i = 0; i < _routeWorld.Count - 1; i++)
            for (int s = 0; s <= 8; s++)
            {
                var p = Vector3.Lerp(_routeWorld[i], _routeWorld[i + 1], s / 8f);
                Primitive(PrimitiveType.Sphere, g.transform, p,
                    Vector3.one * 0.008f * _size, Yellow, 0.85f);
            }

        _mover = Primitive(PrimitiveType.Sphere, g.transform, _routeWorld[0],
            Vector3.one * 0.022f * _size, Yellow).transform;
        return g;
    }

    GameObject BuildPerimeter()
    {
        var g = Group("Perimeter");
        var spinner = new GameObject("Spinner").transform;
        spinner.SetParent(g.transform, false);
        _spinner = spinner;

        float radius = 0.38f * _size;
        const int segments = 36;
        for (int i = 0; i < segments; i += 2)
        {
            float a = i / (float)segments * Mathf.PI * 2f;
            var dash = Primitive(PrimitiveType.Cube, spinner,
                new Vector3(Mathf.Cos(a) * radius, 0.006f, Mathf.Sin(a) * radius),
                new Vector3(0.032f * _size, 0.002f, 0.006f * _size), Red, 0.85f);
            dash.transform.localRotation = Quaternion.Euler(0, -a * Mathf.Rad2Deg + 90f, 0);
        }
        return g;
    }

    Vector3 SampleRoute(float u)
    {
        int segCount = _routeWorld.Count - 1;
        float scaled = u * segCount;
        int i = Mathf.Min((int)scaled, segCount - 1);
        return Vector3.Lerp(_routeWorld[i], _routeWorld[i + 1], scaled - i);
    }
}
