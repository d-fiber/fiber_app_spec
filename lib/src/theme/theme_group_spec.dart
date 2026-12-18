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
import 'package:fiber_app_spec/src/types/type_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One group of a part of the theme, a class of the app given by a getter of the part, such as the `action` colors.
///
/// ```dart
/// final action = Spec.current.themePartNamed('colors')!.groupNamed('action')!;
/// action.className; // 'ActionColors'
/// action.baseClass; // 'BaseActionColors'
/// ```
final class ThemeGroupSpec with Parity {
  /// The getter of the part that gives the group, such as `action`.
  final String name;

  /// The class the app writes for the group, such as `ActionColors`.
  final String className;

  /// The class of fiber_app the group extends, or null when it extends none.
  final String? baseClass;

  /// Whether fiber_app requires the group, as an `@override` getter of the part.
  final bool isRequired;

  /// What the group holds, in a sentence.
  final String doc;

  /// The type of a getter the app adds to the group, or null when the app adds none.
  final TypeSpec? entryType;

  /// What a number of the group counts, or null when its values are not numbers.
  final FieldUnit? unit;

  /// The getters of the group a new app starts with, those fiber_app requires marked [FieldSpec.isRequired].
  final List<FieldSpec> fields;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The group [name] written as [className].
  const ThemeGroupSpec({
    required this.name,
    required this.className,
    required this.fields,
    this.baseClass,
    this.isRequired = false,
    this.doc = '',
    this.entryType,
    this.unit,
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a group from the JSON of a description.
  @internal
  factory ThemeGroupSpec.read(JsonReader json) => ThemeGroupSpec(
    name: json.string('name'),
    className: json.string('className'),
    baseClass: json.optionalString('baseClass'),
    isRequired: json.flag('isRequired'),
    doc: json.optionalString('doc') ?? '',
    entryType: switch (json.optionalString('entryType')) {
      final String type => TypeSpec.parse(type, path: json.pathOf('entryType')),
      null => null,
    },
    unit: json.optionalEnum('unit', FieldUnit.values),
    fields: json.objects('fields', FieldSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// The getter named [name], or null when the group has none.
  FieldSpec? fieldNamed(String name) => fieldIn(fields, name);

  /// The group as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'className': className,
    if (baseClass case final value?) 'baseClass': value,
    if (isRequired) 'isRequired': true,
    if (doc.isNotEmpty) 'doc': doc,
    if (entryType case final value?) 'entryType': value.source,
    if (unit case final value?) 'unit': value.name,
    'fields': <Map<String, Object?>>[for (final field in fields) field.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('className', className)
    ..value('baseClass', baseClass)
    ..value('isRequired', isRequired)
    ..value('doc', doc)
    ..value('entryType', entryType)
    ..value('unit', unit)
    ..value('fields', fields)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
