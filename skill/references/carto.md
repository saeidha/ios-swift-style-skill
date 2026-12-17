# Carto Mobile SDK threading

Carto work does not need the main thread just because it is Carto. What matters is the kind of work:

| Work | Where it runs |
|---|---|
| Add or remove layers | The project's layer wrappers, which run on one serial map queue |
| Slow tile searches (`findFeatures`) | A background queue, with the result delivered on main |
| Data source changes and camera moves | Main. Do not move them off without a confirmed SDK guarantee |
| Map view creation, UIKit overlays, view-model state | Main |

- **Layers:** when the project has wrappers for adding and removing layers, do not call `getLayers()` directly to do it. If the wrappers are asynchronous, do not assume a layer is attached when they return.
- **Tile searches:** read map state such as zoom on main first, then pass the values to the background work.
- **Callbacks:** Carto may call map listeners off main (`onMapIdle` comes from the render thread). Hop to main before touching UI or stored state.

```swift
DispatchQueue.main.async { [weak self] in

    self?.refreshVisiblePins()
}
```
