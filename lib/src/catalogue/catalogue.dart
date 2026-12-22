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
import 'package:fiber_app_spec/src/catalogue/catalogue_values.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_variant.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_widget.dart';
import 'package:fiber_app_spec/src/catalogue/editable_facet.dart';
import 'package:fiber_app_spec/src/catalogue/family_catalogue.dart';
import 'package:fiber_app_spec/src/catalogue/family_variant.dart';
import 'package:fiber_app_spec/src/catalogue/family_widget.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/format/spec_format_exception.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/spec/spec_problem.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';

/// The widget catalogue: what a new app starts with, the values of its theme and the looks of its generated
/// widgets, by family of devices and by platform, in one place.
///
/// The description of fiber_app says what can be set; the catalogue says what is set. The Fiber CLI ships it as the
/// three files of its families, each read by a [FamilyCatalogue], and seeds the design of a new project,
/// `<name>.forge`, from them; [Catalogue.fromFamilies] reads the three as one catalogue, and the one-file format reads
/// as before:
///
/// ```dart
/// final catalogue = Catalogue.fromFamilies(<FamilyCatalogue>[
///   for (final name in <String>['mobile', 'desktop', 'web'])
///     FamilyCatalogue.parse(File('$name.json').readAsStringSync()),
/// ]);
/// print(catalogue.problemsAgainst(Spec.current)); // []
/// catalogue.theme['spacing']!.valueOf('small', PlatformFamily.mobile); // NumberStandard(8)
/// ```
final class Catalogue with Parity {
  /// The version of the catalogue, a date and a number, such as `2026.12.1`, written in the header of each file
  /// generated from it.
  final String version;

  /// The values of the parts of the theme, by the name of their part, such as `colors`.
  final Map<String, CatalogueThemePart> theme;

  /// The generated widgets, by their name, such as `Button`, in the order their files are written.
  final Map<String, CatalogueWidget> widgets;

  /// A catalogue of [version].
  const Catalogue({
    required this.version,
    this.theme = const <String, CatalogueThemePart>{},
    this.widgets = const <String, CatalogueWidget>{},
  });

  /// Reads a catalogue from its decoded JSON.
  ///
  /// Throws a [SpecFormatException] naming the path of the first value that does not fit the format.
  factory Catalogue.fromJson(Object? json) {
    final reader = JsonReader.root(json);
    final version = readCatalogueVersion(reader);
    final theme = reader.optionalObject('theme');
    final widgets = reader.optionalObject('widgets');
    return Catalogue(
      version: version,
      theme: <String, CatalogueThemePart>{
        if (theme != null)
          for (final name in theme.keys) name: CatalogueThemePart.read(theme.object(name)),
      },
      widgets: <String, CatalogueWidget>{
        if (widgets != null)
          for (final name in widgets.keys) name: CatalogueWidget.read(widgets.object(name)),
      },
    );
  }

  /// Reads a catalogue from its JSON text.
  ///
  /// Throws a [SpecFormatException] when the text is not JSON or does not fit the format.
  factory Catalogue.parse(String text) => Catalogue.fromJson(decodeCatalogue(text));

  /// The catalogue the files of [families] make together, such as `mobile.json`, `desktop.json` and `web.json`.
  ///
  /// Its version is the latest of theirs. A part of the theme, a widget or a variant several files write is written
  /// once, with the values of each family, in the order the files first write them; its doc is the first one given.
  /// The facets a widget lists in a file are kept under the family of the file.
  ///
  /// Throws an [ArgumentError] when [families] is empty, when two files are written for the same family, or when a
  /// variant extends another variant in one file than in another, which one catalogue cannot hold.
  factory Catalogue.fromFamilies(List<FamilyCatalogue> families) {
    if (families.isEmpty) throw ArgumentError.value(families, 'families', 'gives no file');
    final seen = <PlatformFamily>[];
    final theme = <String, Map<PlatformFamily, Map<String, StandardValue>>>{};
    final widgets = <String, Map<PlatformFamily, FamilyWidget>>{};
    for (final file in families) {
      if (seen.contains(file.family)) {
        throw ArgumentError.value(families, 'families', 'gives two files of ${file.family.name}');
      }
      seen.add(file.family);
      for (final MapEntry(key: name, value: values) in file.theme.entries) {
        (theme[name] ??= <PlatformFamily, Map<String, StandardValue>>{})[file.family] = values;
      }
      for (final MapEntry(key: name, value: widget) in file.widgets.entries) {
        (widgets[name] ??= <PlatformFamily, FamilyWidget>{})[file.family] = widget;
      }
    }
    return Catalogue(
      version: latestVersion(<String>[for (final file in families) file.version]),
      theme: <String, CatalogueThemePart>{
        for (final MapEntry(key: name, value: values) in theme.entries) name: CatalogueThemePart(values),
      },
      widgets: <String, CatalogueWidget>{
        for (final MapEntry(key: name, value: byFamily) in widgets.entries) name: _joined(name, byFamily),
      },
    );
  }

  static CatalogueWidget _joined(String name, Map<PlatformFamily, FamilyWidget> byFamily) {
    final widgets = byFamily.values;
    final variants = <String, CatalogueVariant>{};
    for (final variantName in _distinct(<String>[for (final widget in widgets) ...widget.variants.keys])) {
      final written = <PlatformFamily, FamilyVariant>{
        for (final MapEntry(key: family, value: widget) in byFamily.entries)
          if (widget.variants[variantName] case final variant?) family: variant,
      };
      final parents = _distinct(<String?>[for (final variant in written.values) variant.extendsVariant]);
      if (parents.length > 1) {
        throw ArgumentError(
          'The variant $variantName of $name extends a different variant in two files: one catalogue cannot hold both.',
        );
      }
      variants[variantName] = CatalogueVariant(
        doc: _firstOf(<String>[for (final variant in written.values) variant.doc]),
        extendsVariant: parents.first,
        families: <PlatformFamily, CatalogueValues>{
          for (final MapEntry(key: family, value: variant) in written.entries)
            if (!variant.values.isEmpty) family: variant.values,
        },
      );
    }
    return CatalogueWidget(
      doc: _firstOf(<String>[for (final widget in widgets) widget.doc]),
      constructorDoc: _firstOf(<String>[for (final widget in widgets) widget.constructorDoc]),
      defaults: <PlatformFamily, CatalogueValues>{
        for (final MapEntry(key: family, value: widget) in byFamily.entries)
          if (!widget.defaults.isEmpty) family: widget.defaults,
      },
      variants: variants,
      editableFacets: <PlatformFamily, List<EditableFacet>>{
        for (final MapEntry(key: family, value: widget) in byFamily.entries)
          if (widget.editableFacets.isNotEmpty) family: widget.editableFacets,
      },
    );
  }

  static List<T> _distinct<T>(List<T> items) {
    final distinct = <T>[];
    for (final item in items) {
      if (!distinct.contains(item)) distinct.add(item);
    }
    return distinct;
  }

  static String _firstOf(List<String> docs) => docs.firstWhere((doc) => doc.isNotEmpty, orElse: () => '');

  /// Every value that does not fit [spec], such as a token the theme does not have, a field a style does not take
  /// or a duration written by hand, and, for a widget that lists its editable facets for a family, a facet its style
  /// does not take or a value on a facet it does not list; empty when the catalogue holds together.
  List<SpecProblem> problemsAgainst(Spec spec) => CatalogueChecker(spec, theme: theme, widgets: widgets).check();

  /// The file of [family]: the values of the theme for [family], and the widgets with defaults or variants for it,
  /// each with the variants written for [family].
  ///
  /// A widget that lists no facets for [family] lists every facet its values set, in the order they are first
  /// written, so that the file holds together the way the catalogue does. A part of a style, such as the track of a
  /// switch, lists the facets set inside it, as `track.background`. [spec] tells the styles of the parts apart, and
  /// is the description of this version of the package unless given:
  ///
  /// ```dart
  /// File('mobile.json').writeAsStringSync(catalogue.toFamily(PlatformFamily.mobile).toJsonText());
  /// ```
  FamilyCatalogue toFamily(PlatformFamily family, {Spec? spec}) => FamilyCatalogue(
    version: version,
    family: family,
    theme: <String, Map<String, StandardValue>>{
      for (final MapEntry(key: name, value: part) in theme.entries)
        if (part.families[family] case final values?) name: values,
    },
    widgets: <String, FamilyWidget>{
      for (final MapEntry(key: name, value: widget) in widgets.entries)
        if (_isWrittenFor(widget, family)) name: _familyWidget(widget, family, spec ?? Spec.current),
    },
  );

  /// The files of the three families, `mobile`, `desktop` and `web`, as [toFamily] writes each with [spec].
  List<FamilyCatalogue> toFamilies({Spec? spec}) => <FamilyCatalogue>[
    for (final family in PlatformFamily.values) toFamily(family, spec: spec),
  ];

  static bool _isWrittenFor(CatalogueWidget widget, PlatformFamily family) =>
      widget.defaults.containsKey(family) ||
      widget.editableFacets.containsKey(family) ||
      widget.variantsOf(family).isNotEmpty ||
      (widget.defaults.isEmpty && widget.variants.isEmpty && widget.editableFacets.isEmpty);

  static FamilyWidget _familyWidget(CatalogueWidget widget, PlatformFamily family, Spec spec) {
    final defaults = widget.defaults[family] ?? const CatalogueValues();
    final variants = <String, FamilyVariant>{
      for (final name in widget.variantsOf(family))
        name: FamilyVariant(
          doc: widget.variants[name]!.doc,
          extendsVariant: widget.variants[name]!.extendsVariant,
          values: widget.variants[name]!.families[family] ?? const CatalogueValues(),
        ),
    };
    final written = _distinct(<String>[
      for (final values in <CatalogueValues>[defaults, for (final variant in variants.values) variant.values])
        for (final object in values.objects)
          for (final MapEntry(key: field, value: value) in object.fields.entries) ..._writtenNames(field, value, spec),
    ]);
    return FamilyWidget(
      doc: widget.doc,
      constructorDoc: widget.constructorDoc,
      editableFacets: widget.editableFacets[family] ?? <EditableFacet>[for (final name in written) EditableFacet(name)],
      defaults: defaults,
      variants: variants,
    );
  }

  static List<String> _writtenNames(String field, StandardValue value, Spec spec) {
    if (value is ObjectStandard && spec.styleNamed(value.type) != null) {
      return <String>[for (final facet in value.fields.keys) '$field.$facet'];
    }
    return <String>[field];
  }

  /// The catalogue as JSON, ready for `jsonEncode`.
  Map<String, Object?> toJson() => <String, Object?>{
    'version': version,
    if (theme.isNotEmpty)
      'theme': <String, Object?>{for (final MapEntry(:key, :value) in theme.entries) key: value.toJson()},
    if (widgets.isNotEmpty)
      'widgets': <String, Object?>{for (final MapEntry(:key, :value) in widgets.entries) key: value.toJson()},
  };

  /// The catalogue as the JSON text of its file, two spaces deep, ending with a line break.
  String toJsonText() => '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';

  @override
  void props(ParityProps props) => props
    ..value('version', version)
    ..value('theme', theme)
    ..value('widgets', widgets);
}
