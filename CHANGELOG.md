## 9.0.0

Describes fiber_app 12.0.0.

### Breaking changes

* `Spec.current.fiberApp` is `12.0.0`, so `isCompatibleWith` no longer accepts fiber_app 11. fiber_app 12 changes no widget, facet, style or value the description holds: its part enums, such as `SwitchPart`, move to files of their own, and the description names no file for them.

| Before | Now |
| --- | --- |
| `Spec.current.fiberApp == '11.0.1'`, `isCompatibleWith('11.0.2')` is `true` | `Spec.current.fiberApp == '12.0.0'`, `isCompatibleWith('11.0.2')` is `false`, `isCompatibleWith('12.0.0')` is `true` |

### Development

* The check of fiber_app reads fiber_app 12.0.0 at its merge commit, `6165e68`.

## 8.1.0

Says how the raw widget behind each generated widget takes each of its parameters, and describes fiber_app 11.0.1.

* `FieldSpec.rawParameter`, a `RawParameterSpec`, gives the `type` and `isRequired` of the raw widget's parameter
  for each parameter of a generated widget. A generated widget may take it more loosely: `Icon` and `Separator` take
  a `Color?` and pass the default of the design when it is null, while `RawIcon` and `RawSeparator` require a
  `Color`. The JSON writes it as `rawParameter`, which stays optional: a description of 8.0 still reads.
* The check of fiber_app compares the `rawParameter` of each parameter of a generated widget with the constructor of
  its raw widget, its type with its nullability and whether it is required, and fails when it is missing or wrong.
* `Spec.current.fiberApp` is `11.0.1`, and the description is checked against that release.

## 8.0.0

Describes fiber_app 11.0.0, uses fiber_parity 3.0.0, types the closed families of the description as sealed classes,
keeps the settings of the app apart from the fields, and follows the fiber_lint rules of the Fiber naming guide.

### Breaking changes

* `Spec.current.fiberApp` is `11.0.0`, so `isCompatibleWith` no longer accepts fiber_app 10.
* The `file` of four values and enums names its own file in fiber_app 11, and the raw widgets keep their folders:
  * `RichTextItem`: `src/widgets/raw/text/rich_text_item.dart`;
  * `RichTextIconPosition`: `src/widgets/raw/text/rich_text_icon_position.dart`;
  * `ReadMoreAlignment`: `src/widgets/raw/text/read_more_alignment.dart`;
  * `IconMotion`: `src/widgets/raw/icon/icon_motion.dart`.
* `FadeReadMore.button` (`ReadMoreButton?`) is `trigger`, a `ReadMoreTrigger` that defaults to
  `const ReadMoreTrigger.text()`: the new sealed value `ReadMoreTrigger` has the variants `TextReadMoreTrigger`,
  `IconReadMoreTrigger` (its `glyph`) and `CustomReadMoreTrigger` (its `builder`, a `ReadMoreTriggerBuilder`, which
  replaces the external `ReadMoreButton`).
* The fields fiber_app 11 takes by position or by name follow it: `BeveledShape.cut`, `ConcentricShape.minRadius`,
  `CutShape.cut`, `PathShape.path`, `RoundedShape.radius` and `HapticPattern.events` are positional, while
  `RichTextItem.text` and `IconGlyph.data` are named, as are the `label` of `Button` and the `data` of `Text` and
  `LinkText`, which their raw widgets now take by name.
* The `gradient` of `GradientFill`, the `shader` of `ShaderFill` and `ShaderFilter`, and the `count` of `StepsEasing`
  are named, as fiber_app 11 takes them.
* `KeyboardFacet.areDescendantsFocusable` is `isDescendantFocusable`, as in fiber_app 11.
* Requires `fiber_parity` 3.0.0 or later. Every spec mixes in its `Parity`, so `props` takes named arguments, and
  `toString` escapes the texts it quotes: a doc with a quote, a backslash or a line break prints `\'`, `\\` or `\n`
  instead of the raw character.
* `ValueSpec` is a sealed family, one class per kind: `DataValueSpec` has the `fields`, `SealedValueSpec` the
  `variants`, `ExtendedValueSpec` nothing more, `ExternalValueSpec` the `editor`. `ValueKind` is removed: switch on
  the class. The JSON keeps its `kind`.
* `NodeSpec` is a sealed family: a `WidgetNodeSpec` builds a `widget`, with its `variant` and `axes`; a
  `ComponentNodeSpec` builds a `component`. `NodeSpec.buildable` names either. A node that names both is refused
  with the new `SpecErrorCode.conflictingKeys`, a node that names neither with `missingKey` on `widget`; neither is a
  problem of `Spec.problems` any more.
* `WidgetVariantsSpec` is a sealed family, one class per source: `CatalogueVariantsSpec`, `TokenVariantsSpec` (with
  `tokens` and `parameter`) and `IconVariantsSpec` (with `parameter`). `VariantSource` is removed; `sourceName` gives
  the name the JSON writes. Variants from `tokens` without `tokens` or `parameter`, or from `icons` without
  `parameter`, are refused with `missingKey`, no longer reported by `Spec.problems`.
* A section of the app holds `SettingSpec`s: each one holds its `field` and has the `availability`, `fallback`,
  `minOs`, `appliedBy`, `targets`, `scope` and `image` that `FieldSpec` no longer has. The JSON is unchanged.
* A constructor or a method with two parameters or more takes them all by name, and a method with one parameter
  takes it by position, as the table says.
* `BoolDefault.value` and `BoolStandard.value` are `isTrue`.
* `CubicStandard` compares and prints its four control points by name, `CubicStandard(x1: 0.2, y1: 0, x2: 0, y2: 1)`,
  instead of one `points` list.

| Removed | Replacement |
|---|---|
| `ValueKind` | the class of the value: `DataValueSpec`, `SealedValueSpec`, `ExtendedValueSpec`, `ExternalValueSpec` |
| `ValueSpec.kind` | `value is DataValueSpec` (and the others); `ValueSpec.kindName` for the name the JSON writes |
| `ValueSpec(kind: ValueKind.data, fields: f)` | `DataValueSpec(fields: f)` |
| `ValueSpec(kind: ValueKind.sealed, variants: v)` | `SealedValueSpec(variants: v)` |
| `ValueSpec(kind: ValueKind.extended)` | `ExtendedValueSpec()` |
| `ValueSpec(kind: ValueKind.external, editor: e)` | `ExternalValueSpec(editor: e)` |
| `ValueSpec.fields`, `ValueSpec.fieldNamed` | `DataValueSpec.fields`, `DataValueSpec.fieldNamed` |
| `ValueSpec.variants`, `ValueSpec.variantNamed` | `SealedValueSpec.variants`, `SealedValueSpec.variantNamed` |
| `ValueSpec.editor` | `ExternalValueSpec.editor` |
| `NodeSpec(widget: w, variant: v, axes: a)` | `WidgetNodeSpec(widget: w, variant: v, axes: a)` |
| `NodeSpec(component: c)` | `ComponentNodeSpec(component: c)` |
| `NodeSpec.widget`, `NodeSpec.variant`, `NodeSpec.axes` | `WidgetNodeSpec.widget`, `.variant`, `.axes` |
| `NodeSpec.component` | `ComponentNodeSpec.component` |
| `node.widget ?? node.component` | `node.buildable` |
| `VariantSource` | the class of the variants: `CatalogueVariantsSpec`, `TokenVariantsSpec`, `IconVariantsSpec` |
| `WidgetVariantsSpec.source` | `variants is TokenVariantsSpec` (and the others); `WidgetVariantsSpec.sourceName` for the JSON name |
| `WidgetVariantsSpec(unnamed: u)` | `CatalogueVariantsSpec(unnamed: u)` |
| `WidgetVariantsSpec(source: VariantSource.tokens, tokens: t, parameter: p)` | `TokenVariantsSpec(tokens: t, parameter: p)` |
| `WidgetVariantsSpec(source: VariantSource.icons, parameter: p)` | `IconVariantsSpec(parameter: p)` |
| `WidgetVariantsSpec.tokens` | `TokenVariantsSpec.tokens` |
| `WidgetVariantsSpec.parameter` | `TokenVariantsSpec.parameter`, `IconVariantsSpec.parameter` |
| `AppSectionSpec.fields` | `AppSectionSpec.settings` |
| `AppSectionSpec(fields: f)` | `AppSectionSpec(settings: s)` |
| `AppSectionSpec.fieldNamed(name)` | `AppSectionSpec.settingNamed(name)` |
| `FieldSpec.availability`, `.fallback`, `.minOs`, `.appliedBy`, `.targets`, `.scope`, `.image` | the same on `SettingSpec`; `SettingSpec.field` holds the rest |
| `PlatformFamily.byName(name)` | `PlatformFamily.values.asNameMap()[name]` |
| `BoolDefault.value` | `BoolDefault.isTrue` |
| `BoolStandard.value` | `BoolStandard.isTrue` |
| `SpecDefault.dartSource(typeName: t)` | `SpecDefault.dartSource(t)` |
| `Spec.facetsFor(widget, family)` | `Spec.facetsFor(widget: widget, family: family)` |
| `TypeSpec.parse(source, path: p)` | `TypeSpec.parse(source: source, path: p)` |
| `NamedTypeSpec(name, ...)` | `NamedTypeSpec(name: name, ...)` |
| `ActionStandard(method, ...)` | `ActionStandard(method: method, ...)` |
| `InstanceStandard(component, ...)` | `InstanceStandard(component: component, ...)` |
| `ImageStandard(asset, ...)` | `ImageStandard(asset: asset, ...)` |
| `StringStandard(key, ...)` | `StringStandard(key: key, ...)` |
| `TokenStandard(path, ...)` | `TokenStandard(path: path, ...)` |
| `EditableFacet(name, ...)` | `EditableFacet(name: name, ...)` |
| value `ReadMoreButton` in the description | `ReadMoreTriggerBuilder` |
| field `FadeReadMore.button` in the description | `FadeReadMore.trigger` |
| field `KeyboardFacet.areDescendantsFocusable` in the description | `KeyboardFacet.isDescendantFocusable` |

### Changes

* The JSON schema describes a setting apart from a field, and requires `tokens` and `parameter` of variants from
  `tokens`, `parameter` of variants from `icons`.
* The package turns on the naming rules of the fiber_lint plugin, and its generated file is analyzed.
* The description is checked against the fiber_app commit of the 11.0.0 release, until its tag exists.
* The check of fiber_app also compares how a generated widget takes each field, by position or by name, with its raw
  widget.
* The check of fiber_app reads a mixin, such as `ThemeFontFamily`, as an extended value.

## 7.0.0

fiber_app groups `lib/src` by family: the description names the new file of each class.

### Breaking changes

* The `file` of 227 facets, styles, widgets, values and enums names its new place in fiber_app, such as
  `src/widgets/facets/box/border/border_facet.dart` for `BorderFacet` and `src/values/design/stroke/stroke_side.dart`
  for `StrokeSide`. A tool that imports a class through its `file` needs the fiber_app that has this layout. The names,
  the fields and every other key are unchanged, and each raw widget keeps the last folder of its file.
* `Spec.current.fiberApp` is `10.0.0`, the version of the fiber_app commit the description is checked against, so
  `isCompatibleWith` no longer accepts fiber_app 9.

### Changes

* The description is checked against the fiber_app commit that has the new layout, until the release that ships it.

## 6.0.1

The sources are reorganised by family, with no change to the API, to the description or to anything the package reads
and writes.

### Changes

* `lib/src` is grouped by concept: the fields with their defaults, rendering, images and settings; the values with
  their enums; the widgets with their styles, facets, variants and components; the app with its native targets; the
  problems and the checking of a description; the widgets and the checking of a catalogue.
* The sealed families `StandardValue`, `SpecDefault` and `TypeSpec` keep one class per file, grouped by kind of value.
* `Spec.problems` and `FamilyCatalogue.problemsAgainst` run one rule per concern over a shared index, and report the
  same problems in the same order.

## 6.0.0

Uses fiber_parity 2.0.0, whose equality is stricter in three edge cases.

### Breaking changes

* The specs compare with the equality of fiber_parity 2.0.0: a `num` of a spec, such as `FieldSpec.min` or
  `NumberDefault.value`, equals another only when both hold the same number exactly, so on the VM an `int` past 2^53 no
  longer equals the `double` that rounds it; a map keyed by NaN compares its values; and a set or a map with an
  equality of its own is matched by the deep equality on both sides. A spec read from JSON or written in Dart with
  ordinary values compares as before. Code that relied on the rounding should convert the numbers to one type first.

### Changes

* Requires `fiber_parity` 2.0.0 or later, its latest version.

## 5.0.0

fiber_app 9.0.0 removes `ThemeFont`: a style of text is the `style` of a `Font`, and a value that differs between the
platforms of a family is written in a `MobileValue` or a `DesktopValue`.

### Breaking changes

* `PerPlatformStandard` and its `{"perPlatform": {"type": ..., "values": ...}}` value are removed, from the reader and
  from the schema: a value that differs between the platforms is a `PlatformMapStandard` of the widget catalogue. A
  description that still holds `perPlatform` reads it as an `UnknownStandard`.
* `FontStandard.dartSource` writes `const Font(...).style` in place of `const ThemeFont.all(Font(...)).style`, which
  needs fiber_app 9.0.0 or later.
* The description follows fiber_app 9.0.0, which removes `FamilyIcon` and `ThemeIcon`: the value `FamilyIcon` is
  removed, `IconGlyph` and `IconData` are described, and `RichTextItem.icon` is an `IconGlyph?`. An icon of
  `FamilyIcons`, which `IconStandard` writes, is a `MobileValue<IconGlyph>` on mobile, a `DesktopValue<IconGlyph>` on
  desktop and an `IconGlyph` on the web.

### Changes

* Describes fiber_app 9.0.0, checked at its commit until its release.

## 4.1.0

* The problems of a catalogue, and of any standard value, report a read of the theme in a `code` value that names no
  token, such as `Theme.sizes.icon.standard` where the sizes of icons are `small`, `medium` and `large`, with
  `unknownToken`. A name after `Theme.` that is not a part of the theme, such as a method, is left to the analyzer.

## 4.0.0

Each value of the widget catalogue is written for every platform of its family, so that each platform can change it on
its own.

### Breaking changes

* A catalogue carries `platforms`, those of its family: `["android", "ios"]` for mobile, `["macos", "windows",
  "linux"]` for desktop and `[]` for the web. `FamilyCatalogue.fromJson` refuses a catalogue without them or with
  others. `FamilyCatalogue.platforms` and `HostPlatform.keysOf` give them.
* On mobile and desktop, each value that is neither an object nor a list is written once per platform, every time,
  even when the platforms give the same value: `{"android": 0.96, "ios": 0.96}`, or `{"macos": 1, "windows": 1,
  "linux": 1}`. The web writes each value once. `PlatformMapStandard` reads such a value.
* The `all` key and the split of a variant and of the defaults of a widget by platform are removed: a variant writes
  its style at `object`, beside `doc` and `extends`, and `defaults` is `{"object": ...}`. `CatalogueValues` is removed;
  `FamilyVariant.values` and `FamilyWidget.defaults` are an `ObjectStandard?`.
* `FamilyWidget.valuesOf` takes the name of the variant alone, `valuesOf('primary')`, and `FamilyWidget.defaultsOf`
  is removed: read the widget of `FamilyCatalogue.resolvedFor` to get the values of one platform.
* `lib/spec/catalogue_family.schema.json` requires `platforms` and a platform map around each value of mobile and
  desktop, and refuses one on the web.

### Added

* `FamilyCatalogue.resolvedFor` gives a `PlatformCatalogue`, the theme and the widgets with the plain values of one
  platform, which a generator compares to write one piece of code for the platforms whose values are equal.
* `FamilyCatalogue.wrapped`, `FamilyWidget.wrappedFor`, `FamilyVariant.wrappedFor` and `StandardValue.wrappedFor`
  write each plain value for every platform of a family, and keep a value already written per platform;
  `FamilyWidget.resolvedFor`, `FamilyVariant.resolvedFor` and `StandardValue.resolvedFor` give the values of one
  platform.
* `problemsAgainst` finds, with its path, a platform left out (`missingPlatform`), a key that is not a platform of the
  family such as `all` (`unknownPlatform`), a platform map around an object or a list (`platformMapOnStructure`), a
  platform map inside a value (`nestedPlatformMap`), a value written once on mobile or desktop
  (`missingPlatformMap`), and a platform map on the web (`platformMapOnWeb`). A problem found the same on several
  platforms is given once.

### Migration

Wrap every value that is neither an object nor a list with every platform of its family, the same value for each,
and move the content of `all` up into its variant, or into `defaults`. `fiber migrate` of the Fiber CLI does it; in
Dart, `FamilyCatalogue.wrapped` writes a catalogue whose values are written once for every platform.

## 3.0.0

No entry of the description is deprecated any more: the key that said so is removed.

### Breaking changes

* `deprecated` is removed from the format, from `lib/spec/fiber_app_spec.schema.json` and from every entry:
  `FacetSpec`, `StyleSpec`, `WidgetSpec`, `SlotSpec`, `ComponentSpec`, `ThemePartSpec`, `ThemeGroupSpec`, `ValueSpec`,
  `VariantSpec`, `EnumSpec`, `EnumValueSpec`, `FieldSpec` and `AppSectionSpec` lose the getter, its parameter, its
  reading and its writing in `toJson`.

## 2.0.1

* The facets `window` and `systemBars` are no longer deprecated: they hold the window and system bar settings a style sets, which the `window` and `systemBars` sections of `app` do not cover.

## 2.0.0

The widget catalogue, one file per family, is the only source of the values of the theme and of the looks of the
widgets. What served fiber_app 6 and the catalogue in one file is removed.

### Breaking changes

* `Catalogue`, `CatalogueWidget`, `CatalogueVariant` and `CatalogueThemePart` are removed, with
  `Catalogue.fromFamilies`, `toFamily` and `toFamilies` and `lib/spec/catalogue.schema.json`. `FamilyCatalogue` reads
  and checks the file of each family, `mobile.json`, `desktop.json` or `web.json`, and `FamilyWidget` gives the values
  of its variants with `valuesOf`, `ancestorsOf` and `isCircular`.
* The parts of styles of the theme, `surfaces`, `buttons`, `switches`, `checkboxes`, `radios` and `segmentedControls`,
  are removed from the description.
* No field carries a `standard` or `standards` any more, neither the getters of the theme, whose values the catalogue
  of each family gives, nor the settings of `app`: `FieldSpec.standard`, `FieldSpec.standards` and
  `FieldSpec.standardFor` are removed. `StandardValue` stays, for the values of the catalogue and of the tree of a
  component.
* `renamedFrom` is removed from the format and from every entry: `FacetSpec`, `StyleSpec`, `WidgetSpec`, `SlotSpec`,
  `ComponentSpec`, `ThemePartSpec`, `ThemeGroupSpec`, `ValueSpec`, `VariantSpec`, `EnumSpec`, `EnumValueSpec`,
  `FieldSpec` and `AppSectionSpec`.
* `VariantSource.themePart`, `WidgetVariantsSpec.themePart` and `WidgetVariantsSpec.excluded` are removed, and
  `WidgetVariantsSpec.constructorOf` returns a `String`.
* `ThemePartSpec.isGivenToTheme` is removed: `Theme` gives every part to `BaseTheme`.

## 1.7.1

* `Catalogue.toFamily` lists the facets set inside a part of a style, such as `track.background` for a switch, in
  place of the name of the part, which no style takes as a facet. It takes an optional `spec`, as does `toFamilies`.

## 1.7.0

* The Fiber CLI ships the catalogue as three files, one per family: `mobile.json`, `desktop.json` and `web.json`, each
  with its own version, the values of the theme of its family and its widgets. `FamilyCatalogue` reads one, checked by
  `lib/spec/catalogue_family.schema.json`. See [the widget catalogue](https://docs.page/d-fiber/fiber_app_spec/catalogue).
* Each widget of a file lists, in order, the facets the user can edit in fiber forge, the facets the inspector shows:
  `FamilyWidget.editableFacets`, each an `EditableFacet` with its `name`, such as `border` or `track.shape`, and the
  `group` of the inspector that shows it. `FamilyWidget.valuesOf` merges the values of a variant as
  `CatalogueWidget.valuesOf` does.
* `FamilyCatalogue.problemsAgainst` finds a facet the style of a widget does not take, a facet listed twice or not
  written for the family, a value on a facet the widget does not list, and a platform of another family, with every
  check of `Catalogue.problemsAgainst`.
* `Catalogue.fromFamilies` puts the three files together into one `Catalogue`, and `Catalogue.toFamily` and
  `toFamilies` write them back. `CatalogueWidget.editableFacets` keeps the facets of each family, written
  `"facets": {"mobile": [...]}`. A catalogue in one file reads and checks as before.
* `SpecProblemCode` adds `unlistedFacet`.

## 1.6.0

* Describes fiber_app 7.1.0: `fiberApp` is `7.1.0`.
  * Adds the raw widgets `RawPresence`, which animates the coming and the going of its child along a `MotionFacet`,
    and `RawPresenceList`, whose children come in one after the other and play their going before they leave it.
  * `motion.appear`, `disappear`, `appearFrom`, `disappearTo` and `stagger` are drawn: `RawPresence` plays them, and so
    does `RawSurface` when the motion of its style sets them. `sizeChange` moves `RawSurface` to its new size.

## 1.5.1

* The docs of the catalogue say how a project uses it: the Fiber CLI copies it into the design of the project,
  `<name>.forge`, which is then the only source of the generated theme and widgets.
* Checks the description against the published fiber_app 7.0.0.

## 1.5.0

* Adds the widget catalogue: `Catalogue` reads the JSON the Fiber CLI ships, the values of the theme and the variants
  of each generated widget by family and by platform, checked by `lib/spec/catalogue.schema.json`.
  `CatalogueWidget.valuesOf` merges a variant with those it extends and with the values of a platform, and
  `Catalogue.problemsAgainst` finds a token, a type or a field the description does not have, a duration or a curve
  written by hand, and a part of the theme built in place of `Theme`. See
  [the widget catalogue](https://docs.page/d-fiber/fiber_app_spec/catalogue).
* `StandardValue.dartSource` takes `isThemeStatic`, to read each token through `Theme`, as in `Theme.spacing.small`.
* Describes fiber_app 7.0.0: `fiberApp` is `7.0.0`.
  * `Surface` is `RawSurface`, and `Spinner` is the generated `Spinner` on `RawSpinner`, with `isEssential`.
  * Adds the generated widgets `Icon`, `Gap`, `Separator`, `Text`, `RichText` and `LinkText`, with their raw widgets
    and their parameters.
  * `motion.properties` takes a list of `PropertyMotion`, with `AnimatedProperty` and `StyleState`.
  * The parts of values name their file in `lib/gen/theme/`, such as `lib/gen/theme/spacing.g.dart`.
* `variants` of a widget takes a `source`: `catalogue`, `tokens` with the part or the group in `tokens`, `icons`, or
  `themePart`. Without one, the variants come from `themePart` when it is set, and from the catalogue otherwise.
* The parts of styles, `surfaces`, `buttons`, `switches`, `checkboxes`, `radios` and `segmentedControls`, are
  deprecated: the catalogue gives the looks of the widgets. They are removed in 2.0.0, with the `standard` and
  `standards` of the fields of the theme, which the catalogue replaces.
* `SpecProblemCode` adds `literalMotion`, `partInstance`, `unknownVariant` and `missingValue`.

## 1.4.1

* Describes fiber_app 6.2.0: `fiberApp` is `6.2.0`, and `SegmentedControl.selectedIndex` is `int?`, null when no
  segment is selected.
* The fields of `layout` are drawn: the button lays out its leading, label and trailing with them.
* The fields of the facets that no style holds, such as `grid`, `scroll` or `input`, are `planned`: no widget takes
  them yet.
* `motion.appear`, `disappear`, `appearFrom`, `disappearTo` and `stagger` are `planned` until fiber_app animates the
  entry and the exit of a widget.

## 1.4.0

* The parts of styles, `surfaces`, `buttons`, `switches`, `checkboxes`, `radios` and `segmentedControls`, name their
  file in `lib/gen/widgets/styles/`, such as `lib/gen/widgets/styles/buttons.g.dart`: fiber forge generates them
  there from the values of the theme, and `Theme` no longer holds them. The parts of values stay in
  `lib/src/common/theme/`. The schema accepts a `file` of a part that ends with `.g.dart`.

## 1.3.0

* Adds `window.initialSize`, the size of the window of a desktop app at the start, 1024 by 640 logical pixels by
  default, written to `MainMenu.xib` on macOS, `main.cpp` on Windows and `my_application.cc` on Linux. The section
  `window` is no longer reserved.
* The targets of `app` name what fiber forge writes:
  * the launch screen of iOS is `LaunchScreen.storyboard`, its background the color `LaunchBackground`, in place of
    `UILaunchScreen` of `Info.plist`;
  * the splash screen of Android uses the compat library: the attributes of `LaunchTheme` have no `android:` prefix,
    the color is `@color/launch_background` of `colors.xml` in light and dark mode, and `launch.background` names
    `postSplashScreenTheme`, `NormalTheme`, the dependency `core-splashscreen`, `MainActivity` and the drawables of
    `flutter create` it removes; the brand image, an attribute of Android 12, goes to `values-v31/styles.xml`;
  * the icons: the background of the adaptive icon in `ic_launcher_background.xml`, its foreground and monochrome
    layers at each density, the three appearances of the icon of iOS, the rounded square of macOS, the sizes of the
    `.ico` of Windows, the entry and the icons of Linux in `linux/packaging`, `favicon.png` and `Icon-180.png` of the
    web.
* `launch.background` no longer names the loader of the web, and `launch.webIndicator` is `planned`: fiber forge
  writes no loader yet.
* Removes the targets `ios.infoPlist.launchScreen` and `web.index.favicon`, which nothing writes, and renames
  `android.theme.windowSplashScreenBrandingImage` to `android.themeV31.windowSplashScreenBrandingImage`.
* Describes `HapticKind` and `SoundFacet.isSilentModeRespected` as fiber_app 5.1.0 plays them: every kind plays as iOS
  and Android play it, and the silent mode is respected on iOS and Android, true when unset. A sound file of the app
  plays nothing on a desktop alone.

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
