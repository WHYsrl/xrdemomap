// TableInteraction.cs
// Interazione minima da fiera: pinch+drag orizzontale per ruotare il tavolo,
// tap sul tavolo per passare alla città successiva.
// Usa gli SpatialPointerDevice di PolySpatial (visionOS).

using UnityEngine;
#if UNITY_VISIONOS || UNITY_EDITOR
using UnityEngine.InputSystem.EnhancedTouch;
using Touch = UnityEngine.InputSystem.EnhancedTouch.Touch;
#endif

public class TableInteraction : MonoBehaviour
{
    [Tooltip("Radice che ruota (TableRoot)")]
    public Transform tableRoot;
    public TacticalTableController controller;

    [Tooltip("Gradi di rotazione per punto di drag")]
    public float rotateSpeed = 0.25f;

    float _tapTimer;

#if UNITY_VISIONOS || UNITY_EDITOR
    void OnEnable()  => EnhancedTouchSupport.Enable();
    void OnDisable() => EnhancedTouchSupport.Disable();

    void Update()
    {
        if (Touch.activeTouches.Count == 0) return;
        var touch = Touch.activeTouches[0];

        switch (touch.phase)
        {
            case UnityEngine.InputSystem.TouchPhase.Began:
                _tapTimer = Time.time;
                break;

            case UnityEngine.InputSystem.TouchPhase.Moved:
                tableRoot.Rotate(0f, -touch.delta.x * rotateSpeed, 0f, Space.World);
                break;

            case UnityEngine.InputSystem.TouchPhase.Ended:
                // tap breve e fermo → città successiva
                if (Time.time - _tapTimer < 0.25f && touch.delta.magnitude < 2f)
                    controller.NextCity();
                break;
        }
    }
#endif
}
