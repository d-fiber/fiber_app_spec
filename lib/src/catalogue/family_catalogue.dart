// Copyright (C) 2026 Fiber
//
// All rights reserved. This script, including its code and logic, is the
// exclusive property of Fiber. Redistribution, reproduction,
// or modification of any part of this script is strictly prohibited
// without prior written permission from Fiber.
//
// Conditions of use:
// - The code may not be copied, duplicated, or used, in whole or in part,
//   for any purpose without explicit authorization.
// - Redistribution of this code, with or without modification, is not
//   permitted unless expressly agreed upon by Fiber.
// - The name "Fiber" and any associated branding, logos, or
//   trademarks may not be used to endorse or promote derived products
//   or services without prior written approval.
//
// Disclaimer:
// THIS SCRIPT AND ITS CODE ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND,
// EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE, OR NON-INFRINGEMENT. IN NO EVENT SHALL
// Fiber BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
// EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING BUT NOT LIMITED TO LOSS OF USE,
// DATA, PROFITS, OR BUSINESS INTERRUPTION) ARISING OUT OF OR RELATED TO THE USE
// OR INABILITY TO USE THIS SCRIPT, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Unauthorized copying or reproduction of this script, in whole or in part,
// is a violation of applicable intellectual property laws and will result
// in legal action.
import 'dart:convert';

import 'package:fiber_app_spec/src/catalogue/checking/catalogue_checker.dart';
import 'package:fiber_app_spec/src/catalogue/json/catalogue_json.dart';
import 'package:fiber_app_spec/src/catalogue/platform_catalogue.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/family_widget.dart';
import 'package:fiber_app_spec/src/format/errors/spec_format_exception.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';

/// The widget catalogue of one family of devices, mobile, desktop or web, as the Fiber CLI assembles it from
/// `catalogues/<family>/theme.json` and the files of its widgets.
///
/// The description of fiber_app says what can be set; the catalogue says what is set: what a new app starts with, the
/// values of its theme and the looks of its generated widgets. The Fiber CLI seeds the design of a new project,
/// `<name>.forge`, from the catalogues of its families. Each carries its own [version], the [platforms] of its
/// [family], the values of its theme, and its widgets, each with the facets the user can edit in fiber forge and their
/// values by variant.
///
/// Each value is written once per platform of the family, every time, even when they are the same: `{"android": x,
/// "ios": y}` in mobile, `{"macos": x, "windows": y, "linux": z}` in desktop, and the value alone on the web. The
/// platform map goes around each value that is not an object nor a list, once on every path from the root:
///
/// ```json
/// {
///   "version": "2026.12.1",
///   "family": "mobile",
///   "platforms": ["android", "ios"],
///   "theme": {"spacing": {"small": {"android": 8, "ios": 8}}},
///   "widgets": {"Button": {"variants": {"primary": {"object": {"type": "ButtonStyle", "fields": {...}}}}}}
/// }
/// ```
///
/// [resolvedFor] gives the plain values of one platform:
///
/// ```dart
/// final mobile = FamilyCatalogue.parse(mobileText); // the document the Fiber CLI assembles for mobile
/// print(mobile.problemsAgainst(Spec.current)); // []
/// mobile.resolvedFor(HostPlatform.ios).theme['spacing']!['small']; // NumberStandard(8)
/// mobile.widgets['Button']!.editableFacets.first.name; // 'spacing'
/// ```
final class FamilyCatalogue with Parity {
  /// The version of the file, a date and a number, such as `2026.12.1`, written in the header of each file generated
  /// from it.
  final String version;

  /// The family of devices the catalogue is written for.
  final PlatformFamily family;

  /// The values of the parts of the theme, by the name of their part, such as `colors`, then by their path in the
  /// part: `small` for a field of the part, `action.primary` for a field of a group. Each is written per platform.
  final Map<String, Map<String, StandardValue>> theme;

  /// The generated widgets, by their name, such as `Button`, in the order their files are written.
  final Map<String, FamilyWidget> widgets;

  /// The catalogue of [family] at [version].
  const FamilyCatalogue({
    required this.version,
    required this.family,
    this.theme = const <String, Map<String, StandardValue>>{},
    this.widgets = const <String, FamilyWidget>{},
  });

  /// Reads the catalogue of a family from its decoded JSON.
  ///
  /// Throws a [SpecFormatException] naming the path of the first value that does not fit the format, such as
  /// `platforms` when it does not list the platforms of the family.
  factory FamilyCatalogue.fromJson(Object? json) {
    final reader = JsonReader.root(json);
    final version = readCatalogueVersion(reader);
    final family = familyNamed(name: reader.string('family'), path: reader.pathOf('family'));
    readCataloguePlatforms(json: reader, family: family);
    final theme = reader.optionalObject('theme');
    final widgets = reader.optionalObject('widgets');
    return FamilyCatalogue(
      version: version,
      family: family,
      theme: <String, Map<String, StandardValue>>{
        if (theme != null)
          for (final name in theme.keys) name: _values(theme.object(name)),
      },
      widgets: <String, FamilyWidget>{
        if (widgets != null)
          for (final name in widgets.keys) name: FamilyWidget.read(widgets.object(name)),
      },
    );
  }

  /// Reads the catalogue of a family from its JSON text.
  ///
  /// Throws a [SpecFormatException] when the text is not JSON or does not fit the format.
  factory FamilyCatalogue.parse(String text) => FamilyCatalogue.fromJson(decodeCatalogue(text));

  static Map<String, StandardValue> _values(JsonReader json) => <String, StandardValue>{
    for (final key in json.keys) key: StandardValue.read(json: json.raw(key), path: json.pathOf(key)),
  };

  /// The platforms each value is written for, in their order: those [HostPlatform.keysOf] gives for [family], and
  /// none on the web.
  List<HostPlatform> get platforms => HostPlatform.keysOf(family);

  /// Every value that does not fit [spec], such as a token the theme does not have, a field a style does not take or
  /// a duration written by hand, every facet a widget lists that its style does not take or lists twice, every facet
  /// its values set without listing it, and every value not written once per platform: a platform left out, a key
  /// that names none such as `all`, a platform map around an object or a list, a value without one on mobile and
  /// desktop, and a platform map on the web. Empty when the catalogue holds together.
  ///
  /// ```dart
  /// for (final problem in mobile.problemsAgainst(Spec.current)) {
  ///   print(problem); // theme[spacing][small]: gives no value for ios.
  /// }
  /// ```
  List<SpecProblem> problemsAgainst(Spec spec) =>
      CatalogueChecker(spec: spec, family: family, theme: theme, widgets: widgets).check();

  /// The catalogue as [platform], a platform of [family], takes it: each value written per platform replaced by the
  /// one of [platform]. On the web, whose values are written once, each platform takes them as they are.
  ///
  /// Throws an [ArgumentError] when [platform] is not of [family], and a [StateError] when a value gives nothing for
  /// [platform], which [problemsAgainst] finds first.
  PlatformCatalogue resolvedFor(HostPlatform platform) {
    if (platform.family != family) {
      throw ArgumentError.value(platform, 'platform', 'is not a platform of ${family.name}');
    }
    return PlatformCatalogue(
      version: version,
      platform: platform,
      theme: <String, Map<String, StandardValue>>{
        for (final MapEntry(key: name, value: values) in theme.entries)
          name: <String, StandardValue>{
            for (final MapEntry(:key, :value) in values.entries) key: value.resolvedFor(platform),
          },
      },
      widgets: <String, FamilyWidget>{
        for (final MapEntry(:key, :value) in widgets.entries) key: value.resolvedFor(platform),
      },
    );
  }

  /// The catalogue with each value written for every platform of [family], as [StandardValue.wrappedFor] writes it:
  /// a value written once is given to each platform, and a value already written per platform is kept.
  ///
  /// It turns a catalogue whose values are written once into one that fits the format, each platform with the same
  /// values:
  ///
  /// ```dart
  /// const FamilyCatalogue(
  ///   version: '2026.12.1',
  ///   family: PlatformFamily.mobile,
  ///   theme: <String, Map<String, StandardValue>>{'spacing': <String, StandardValue>{'small': NumberStandard(8)}},
  /// ).wrapped().toJson()['theme']; // {spacing: {small: {android: 8, ios: 8}}}
  /// ```
  FamilyCatalogue wrapped() => FamilyCatalogue(
    version: version,
    family: family,
    theme: <String, Map<String, StandardValue>>{
      for (final MapEntry(key: name, value: values) in theme.entries)
        name: <String, StandardValue>{
          for (final MapEntry(:key, :value) in values.entries) key: value.wrappedFor(family),
        },
    },
    widgets: <String, FamilyWidget>{
      for (final MapEntry(:key, :value) in widgets.entries) key: value.wrappedFor(family),
    },
  );

  /// The catalogue as JSON, ready for `jsonEncode`.
  Map<String, Object?> toJson() => <String, Object?>{
    'version': version,
    'family': family.name,
    'platforms': platforms.map((platform) => platform.name).toList(),
    if (theme.isNotEmpty)
      'theme': <String, Object?>{
        for (final MapEntry(key: name, value: values) in theme.entries)
          name: <String, Object?>{for (final MapEntry(:key, :value) in values.entries) key: value.toJson()},
      },
    if (widgets.isNotEmpty)
      'widgets': <String, Object?>{for (final MapEntry(:key, :value) in widgets.entries) key: value.toJson()},
  };

  /// The catalogue as its JSON text, two spaces deep, ending with a line break.
  String toJsonText() => '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';

  @override
  void props(ParityProps props) => props
    ..value(name: 'version', value: version)
    ..value(name: 'family', value: family)
    ..value(name: 'theme', value: theme)
    ..value(name: 'widgets', value: widgets);
}
