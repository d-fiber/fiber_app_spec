<h1 align="center">fiber_app_spec</h1>

<p align="center">
  <strong>The single description of the Fiber widgets, facets and theme parts.</strong>
</p>

<p align="center">
  <a href="https://pub.dev/packages/fiber_app_spec"><img src="https://img.shields.io/pub/v/fiber_app_spec.svg" alt="pub version"></a>
  <a href="https://github.com/d-fiber/fiber_app_spec/actions/workflows/ci.yml"><img src="https://github.com/d-fiber/fiber_app_spec/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://github.com/d-fiber/fiber_app_spec/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-proprietary-lightgrey.svg" alt="License"></a>
</p>

<p align="center">
  <a href="https://docs.page/d-fiber/fiber_app_spec">Documentation</a> |
  <a href="https://pub.dev/documentation/fiber_app_spec/latest/">API reference</a> |
  <a href="https://github.com/d-fiber/fiber_app_spec/blob/main/CHANGELOG.md">Changelog</a>
</p>

fiber_app, Fiber Forge and the Fiber CLI read this package so that all three agree on every widget, every facet and
every part of a theme. One JSON file, checked by a JSON schema, describes each facet and each of its fields, with their
types, defaults, bounds, units and families of devices. It is pure Dart and works on every platform, the browser
included.

## Usage

```dart
import 'package:fiber_app_spec/fiber_app_spec.dart';

void main() {
  final border = Spec.current.facetNamed('border')!;
  for (final field in border.fields) {
    print('${field.name}: ${field.type}${field.isPerState ? ' (per state)' : ''}');
  }
}
```

An app on fiber_app has every field described here when `Spec.current.isCompatibleWith(version)` is true for the
version in its `pubspec.lock`.

The widget catalogue of the Fiber CLI gives the values of the theme and the looks of the generated widgets, one
catalogue per family of devices, each value written for every platform of the family, such as
`{"android": 0.96, "ios": 0.96}`. `FamilyCatalogue` reads one, checks it against the description, and gives the
plain values of one platform:

```dart
final mobile = FamilyCatalogue.parse(mobileText);
print(mobile.problemsAgainst(Spec.current)); // []
final ios = mobile.resolvedFor(HostPlatform.ios);
```

The [documentation](https://docs.page/d-fiber/fiber_app_spec) explains the format, and how to add a widget or a field.

## License

Copyright (C) 2026 Fiber. All rights reserved. The terms are in [LICENSE](https://github.com/d-fiber/fiber_app_spec/blob/main/LICENSE).
