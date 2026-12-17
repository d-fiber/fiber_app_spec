## 1.0.0

* Adds `Spec`, the description of the Fiber widgets, facets, styles, values, enums and theme parts, read from JSON with
  `Spec.fromJson` and `Spec.parse`, and shipped as `Spec.current` on every platform, the browser included.
* Adds `FacetSpec`, `FieldSpec`, `TypeSpec`, `ValueSpec`, `VariantSpec`, `EnumSpec`, `StyleSpec`, `PartSpec`,
  `WidgetSpec`, `WidgetVariantsSpec`, `ThemePartSpec`, `ThemeGroupSpec` and `StatesSpec` to read each part of it.
* Adds `Spec.problems`, which lists what does not hold together, such as a type nobody declares.
* Adds `Spec.isCompatibleWith`, which tells whether an app on a given fiber_app has every field described.
* Adds `SpecFormatException` and `SpecErrorCode`, which name the path of a fault in the JSON.
* Adds `PlatformFamily`, the families of devices a Fiber app runs on.
