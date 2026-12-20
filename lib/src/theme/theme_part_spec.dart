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

import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/fields/field_unit.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/theme/theme_group_spec.dart';
import 'package:fiber_app_spec/src/types/type_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One part of the theme of an app, such as its spacing or its surfaces: the class the app writes, the class of
/// fiber_app it extends, and the getters it holds.
///
/// The app holds each part in [file]. A part of values, such as the spacing, lives in `lib/src/common/theme/`, and its
/// `Theme` holds it as `static const <className> <name>`. A part of styles, such as the buttons, is generated from
/// those values into `lib/gen/widgets/styles/`, where the widgets built on it read it, and `Theme` does not hold it. A
/// part whose [entryType] is set lets the app add its own getters of that type; [fields] are those a new app starts
/// with:
///
/// ```dart
/// final spacing = Spec.current.themePartNamed('spacing')!;
/// spacing.entryType?.source; // 'double'
/// spacing.unit; // FieldUnit.logicalPixels
/// spacing.fields.map((field) => field.name); // none, tiny, extraSmall, ...
/// ```
final class ThemePartSpec with Parity {
  /// The name of the part, such as `spacing`: the field of `Theme` that holds a part of values.
  final String name;

  /// The class the app writes, such as `Spacing`.
  final String className;

  /// The class of fiber_app it extends, such as `BaseSpacing`.
  final String baseClass;

  /// The file of the app that holds the part, from the root of the app, such as `lib/src/common/theme/spacing.dart`
  /// for a part of values or `lib/gen/widgets/styles/buttons.g.dart` for a part of styles.
  final String file;

  /// The families of devices the part is written for.
  final List<PlatformFamily> families;

  /// Whether `Theme` gives the part to the constructor of `BaseTheme`, because fiber_app reads it.
  final bool isGivenToTheme;

  /// What the part holds, in a sentence.
  final String doc;

  /// The type of a getter the app adds to the part, or null when the app adds none.
  final TypeSpec? entryType;

  /// What a number of the part counts, or null when its values are not numbers.
  final FieldUnit? unit;

  /// The getters of the part a new app starts with, those fiber_app requires marked [FieldSpec.isRequired].
  final List<FieldSpec> fields;

  /// The groups of the part, each a class of its own given by a getter, such as the `action` colors.
  final List<ThemeGroupSpec> groups;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The part [name] written as [className].
  const ThemePartSpec({
    required this.name,
    required this.className,
    required this.baseClass,
    required this.file,
    required this.families,
    this.isGivenToTheme = false,
    this.doc = '',
    this.entryType,
    this.unit,
    this.fields = const <FieldSpec>[],
    this.groups = const <ThemeGroupSpec>[],
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a part from the JSON of a description.
  @internal
  factory ThemePartSpec.read(JsonReader json) => ThemePartSpec(
    name: json.string('name'),
    className: json.string('className'),
    baseClass: json.string('baseClass'),
    file: json.string('file'),
    families: json.optionalEnums('families', PlatformFamily.values) ?? (throw json.missing('families')),
    isGivenToTheme: json.flag('isGivenToTheme'),
    doc: json.optionalString('doc') ?? '',
    entryType: switch (json.optionalString('entryType')) {
      final String type => TypeSpec.parse(type, path: json.pathOf('entryType')),
      null => null,
    },
    unit: json.optionalEnum('unit', FieldUnit.values),
    fields: json.objects('fields', FieldSpec.read),
    groups: json.objects('groups', ThemeGroupSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// The getter named [name], or null when the part has none.
  FieldSpec? fieldNamed(String name) => fieldIn(fields, name);

  /// The group named [name], or null when the part has none.
  ThemeGroupSpec? groupNamed(String name) {
    for (final group in groups) {
      if (group.name == name) return group;
    }
    return null;
  }

  /// The part as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'className': className,
    'baseClass': baseClass,
    'file': file,
    'families': <String>[for (final family in families) family.name],
    if (isGivenToTheme) 'isGivenToTheme': true,
    if (doc.isNotEmpty) 'doc': doc,
    if (entryType case final value?) 'entryType': value.source,
    if (unit case final value?) 'unit': value.name,
    if (fields.isNotEmpty) 'fields': <Map<String, Object?>>[for (final field in fields) field.toJson()],
    if (groups.isNotEmpty) 'groups': <Map<String, Object?>>[for (final group in groups) group.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('className', className)
    ..value('baseClass', baseClass)
    ..value('file', file)
    ..value('families', families)
    ..value('isGivenToTheme', isGivenToTheme)
    ..value('doc', doc)
    ..value('entryType', entryType)
    ..value('unit', unit)
    ..value('fields', fields)
    ..value('groups', groups)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
