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

import 'package:fiber_app_spec/src/catalogue/catalogue_checker.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_families.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_theme_part.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_widget.dart';
import 'package:fiber_app_spec/src/catalogue/family_widget.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/format/spec_format_exception.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/spec/spec_problem.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';

/// The catalogue of one family of devices: `mobile.json`, `desktop.json` or `web.json`, the three files the Fiber CLI
/// ships.
///
/// Each file carries its own [version], the values of the theme of its [family], and its widgets, each with the facets
/// the user can edit in fiber forge and their default values by variant. In `mobile.json` a value can differ on `ios`
/// and `android`, in `desktop.json` on `macos`, `windows` and `linux`; the web takes only `all`:
///
/// ```dart
/// final mobile = FamilyCatalogue.parse(File('mobile.json').readAsStringSync());
/// print(mobile.problemsAgainst(Spec.current)); // []
/// mobile.theme['spacing']!['small']; // NumberStandard(8)
/// mobile.widgets['Button']!.editableFacets.first.name; // 'spacing'
/// ```
///
/// `Catalogue.fromFamilies` puts the three files together into one `Catalogue`, and `Catalogue.toFamily` takes the
/// file of one family out of it.
final class FamilyCatalogue with Parity {
  /// The version of the file, a date and a number, such as `2026.12.1`, written in the header of each file generated
  /// from it.
  final String version;

  /// The family of devices the file is written for.
  final PlatformFamily family;

  /// The values of the parts of the theme, by the name of their part, such as `colors`, then by their path in the
  /// part: `small` for a field of the part, `action.primary` for a field of a group.
  final Map<String, Map<String, StandardValue>> theme;

  /// The generated widgets, by their name, such as `Button`, in the order their files are written.
  final Map<String, FamilyWidget> widgets;

  /// The file of [family] at [version].
  const FamilyCatalogue({
    required this.version,
    required this.family,
    this.theme = const <String, Map<String, StandardValue>>{},
    this.widgets = const <String, FamilyWidget>{},
  });

  /// Reads the file of a family from its decoded JSON.
  ///
  /// Throws a [SpecFormatException] naming the path of the first value that does not fit the format.
  factory FamilyCatalogue.fromJson(Object? json) {
    final reader = JsonReader.root(json);
    final version = readCatalogueVersion(reader);
    final family = familyNamed(reader.string('family'), path: reader.pathOf('family'));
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

  /// Reads the file of a family from its JSON text.
  ///
  /// Throws a [SpecFormatException] when the text is not JSON or does not fit the format.
  factory FamilyCatalogue.parse(String text) => FamilyCatalogue.fromJson(decodeCatalogue(text));

  static Map<String, StandardValue> _values(JsonReader json) => <String, StandardValue>{
    for (final key in json.keys) key: StandardValue.read(json.raw(key), path: json.pathOf(key)),
  };

  /// Every value that does not fit [spec], as `Catalogue.problemsAgainst` finds them, every facet a widget lists that
  /// its style does not take or lists twice, and every facet its values set without listing it; empty when the file
  /// holds together.
  ///
  /// ```dart
  /// for (final problem in mobile.problemsAgainst(Spec.current)) {
  ///   print(problem); // widgets[Button].variants[primary].all: sets shadow, which Button does not list in its facets.
  /// }
  /// ```
  List<SpecProblem> problemsAgainst(Spec spec) => CatalogueChecker(
    spec,
    theme: <String, CatalogueThemePart>{
      for (final MapEntry(key: name, value: values) in theme.entries)
        name: CatalogueThemePart(<PlatformFamily, Map<String, StandardValue>>{family: values}),
    },
    widgets: <String, CatalogueWidget>{
      for (final MapEntry(key: name, value: widget) in widgets.entries) name: widget.toCatalogueWidget(family),
    },
    family: family,
  ).check();

  /// The file as JSON, ready for `jsonEncode`.
  Map<String, Object?> toJson() => <String, Object?>{
    'version': version,
    'family': family.name,
    if (theme.isNotEmpty)
      'theme': <String, Object?>{
        for (final MapEntry(key: name, value: values) in theme.entries)
          name: <String, Object?>{for (final MapEntry(:key, :value) in values.entries) key: value.toJson()},
      },
    if (widgets.isNotEmpty)
      'widgets': <String, Object?>{for (final MapEntry(:key, :value) in widgets.entries) key: value.toJson()},
  };

  /// The file as its JSON text, two spaces deep, ending with a line break.
  String toJsonText() => '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';

  @override
  void props(ParityProps props) => props
    ..value('version', version)
    ..value('family', family)
    ..value('theme', theme)
    ..value('widgets', widgets);
}
