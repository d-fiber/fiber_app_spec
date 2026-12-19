## 1.2.2

* Tests with `json_schema` 5.2.3, its latest version.

## 1.2.1

* The standard segmented control of the desktop and web families writes its labels with `fonts.body1` and
  `fonts.body1Strong`: `fonts.body2` and `fonts.body2Strong` belong to the mobile family only.
* `Spec.problems` reports, as `unknownToken`, a standard that names a token its family does not have.

## 1.2.0

* Describes the controls of fiber_app 5.0.0: the themed widgets `Switch`, `Checkbox`, `Radio` and `SegmentedControl`
  with their content, parameters and states, and the value `Segment`, a segment of a segmented control.
* Adds their composed styles, `SwitchStyle`, `CheckboxStyle`, `RadioStyle` and `SegmentedControlStyle`, made of parts
  drawn with `ControlPartStyle`, `SegmentStyle` and `DividerPartStyle`: the track, the thumb and the mark of a control,
  the segments, the thumb and the dividers of a segmented control.
* Adds the theme parts `switches`, `checkboxes`, `radios` and `segmentedControls`, each with the getter `standard` and
  the style a new app starts with on each family.
* The facet `haptics` is written for the mobile family only, since Windows and Linux have no haptics; its fields lose
  their own families.
* A standard of a composed style may give its parts next to its facets.

## 1.1.0

* Describes the buttons of fiber_app 3.0.0: the styles `ButtonStyle` and `IconButtonStyle`, the themed widgets
  `Button` and `IconButton` with their slots, content, parameters and states, and the raw widget `Spinner`, the loader
  a button shows while its action runs.
* Adds the theme part `buttons`, whose getters are the variants of both buttons: `primary`, `secondary` and `text` for
  `Button`, `plain` and `filled` for `IconButton`, each with the style a new app starts with on each family.
* Adds the external type `FutureOr`, which the actions of a button return.
* The check against fiber_app reads the positional parameter of a themed widget, such as the label of `Button`.

## 1.0.0

* Adds `Spec`, the description of the Fiber widgets, facets, styles, values, enums and theme parts, read from JSON with
  `Spec.fromJson` and `Spec.parse`, and shipped as `Spec.current` on every platform, the browser included.
* Adds `FacetSpec`, `FieldSpec`, `TypeSpec`, `ValueSpec`, `VariantSpec`, `EnumSpec`, `StyleSpec`, `PartSpec`,
  `WidgetSpec`, `SlotSpec`, `WidgetVariantsSpec`, `VariantAxisSpec`, `ThemePartSpec`, `ThemeGroupSpec` and `StatesSpec`
  to read each part of it.
* Adds the 42 facets of fiber_app 2.0.0, its widgets, every value and enum their fields take, and the 15 parts of a
  theme with their getters and the values a new app starts with on each family.
* Adds `Spec.tokenClassOf`, which finds the class that holds a token of the theme.
* Adds `ComponentSpec` and `NodeSpec`, a component built from the widgets and the tree of nodes it draws.
* Adds `StandardValue`, the typed value a field starts with or a node sets, from a number to a color per mode, a token,
  a gradient, a translated text, a binding to a provider, an instance of a component, an image, a localized text or a
  value per platform, written as Dart by `dartSource`.
* Adds `renamedFrom` and `deprecated` to every entry, `tokens` and `rendering` to a field, and `editor` to an external
  value.
* Adds `Spec.platforms`, the systems an app targets, and `Spec.app`, the settings of the shell of an app in sections
  written to native targets shared by the Fiber CLI and Fiber Forge.
* Adds the availability, fallback, minimum version, applier, native targets, scope and image constraints of a field, and
  the availability of a value of an enum.
* Reads a key, a family, a unit or a kind of standard a newer description adds without failing.
* Adds `Spec.problems`, which lists what does not hold together, such as a type nobody declares.
* Adds `Spec.isCompatibleWith`, which tells whether an app on a given fiber_app has every field described.
* Adds `SpecFormatException` and `SpecErrorCode`, which name the path of a fault in the JSON.
* Adds `PlatformFamily`, the families of devices a Fiber app runs on.
