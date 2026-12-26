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

import 'package:fiber_app_spec/src/fields/defaults/default_reader.dart';
import 'package:fiber_app_spec/src/fields/defaults/spec_default.dart';
import 'package:fiber_app_spec/src/fields/field_unit.dart';
import 'package:fiber_app_spec/src/fields/raw_parameter_spec.dart';
import 'package:fiber_app_spec/src/fields/rendering/rendering_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/types/type_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One field: of a facet, of a value, a parameter of a widget or a getter of a theme part.
///
/// It says everything a tool needs to write it, edit it or check it: its [type], whether it is [isRequired] or
/// [isPositional], its [defaultValue], its bounds, its [unit] and the families it is written for:
///
/// ```dart
/// final opacity = Spec.current.facetNamed('effects')!.fieldNamed('opacity')!;
/// opacity.type.source; // 'States<double>?'
/// opacity.isPerState; // true
/// opacity.max; // 1
/// ```
final class FieldSpec with Parity {
  /// The name of the field, as Dart writes it.
  final String name;

  /// The type of the field.
  final TypeSpec type;

  /// What the field is for, in a sentence, for the help of an editor.
  final String doc;

  /// Whether the constructor requires the field.
  final bool isRequired;

  /// Whether the constructor takes the field without its name, as its first argument.
  final bool isPositional;

  /// The value the field takes when it is not given, or null when it has none.
  final SpecDefault? defaultValue;

  /// The smallest value the field accepts, or null when it has no bound.
  final num? min;

  /// The largest value the field accepts, or null when it has no bound.
  final num? max;

  /// What the number counts, or null when it is not a number or counts nothing in particular.
  final FieldUnit? unit;

  /// The families the field is written for, or null when it follows the facet, widget or part it belongs to.
  final List<PlatformFamily>? families;

  /// The parts and groups of the theme whose tokens the field takes, such as `spacing` or `colors.action`, empty
  /// when it takes none.
  final List<String> tokens;

  /// How fiber_app draws the field, or null when it draws it.
  final RenderingSpec? rendering;

  /// How the raw widget takes the field, for a parameter of a generated widget, or null for any other field.
  final RawParameterSpec? rawParameter;

  /// A field named [name] of [type].
  const FieldSpec({
    required this.name,
    required this.type,
    this.doc = '',
    this.isRequired = false,
    this.isPositional = false,
    this.defaultValue,
    this.min,
    this.max,
    this.unit,
    this.families,
    this.tokens = const <String>[],
    this.rendering,
    this.rawParameter,
  });

  /// Reads a field from the JSON of a description.
  @internal
  factory FieldSpec.read(JsonReader json) {
    final type = TypeSpec.parse(source: json.string('type'), path: json.pathOf('type'));
    return FieldSpec(
      name: json.string('name'),
      type: type,
      doc: json.optionalString('doc') ?? '',
      isRequired: json.flag('isRequired'),
      isPositional: json.flag('isPositional'),
      defaultValue: readDefault(json: json, type: type),
      min: json.optionalNumber('min'),
      max: json.optionalNumber('max'),
      unit: json.optionalEnum(key: 'unit', values: FieldUnit.values),
      families: json.optionalEnums(key: 'families', values: PlatformFamily.values),
      tokens: json.strings('tokens'),
      rendering: switch (json.optionalObject('rendering')) {
        final JsonReader rendering => RenderingSpec.read(rendering),
        null => null,
      },
      rawParameter: switch (json.optionalObject('rawParameter')) {
        final JsonReader rawParameter => RawParameterSpec.read(rawParameter),
        null => null,
      },
    );
  }

  /// Whether the value of the field changes with the state of the widget.
  bool get isPerState => type.isPerState;

  /// The families the field is written for, those of its [owner] when the field names none.
  List<PlatformFamily> familiesWithin(List<PlatformFamily> owner) => families ?? owner;

  /// The field as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'type': type.source,
    if (doc.isNotEmpty) 'doc': doc,
    if (isRequired) 'isRequired': true,
    if (isPositional) 'isPositional': true,
    if (defaultValue case final value?) 'default': value.toJson(),
    if (min case final value?) 'min': value,
    if (max case final value?) 'max': value,
    if (unit case final value?) 'unit': value.name,
    if (families case final value?) 'families': value.map((family) => family.name).toList(),
    if (tokens.isNotEmpty) 'tokens': tokens,
    if (rendering case final value?) 'rendering': value.toJson(),
    if (rawParameter case final value?) 'rawParameter': value.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'name', value: name)
    ..value(name: 'type', value: type)
    ..value(name: 'doc', value: doc)
    ..value(name: 'isRequired', value: isRequired)
    ..value(name: 'isPositional', value: isPositional)
    ..value(name: 'defaultValue', value: defaultValue)
    ..value(name: 'min', value: min)
    ..value(name: 'max', value: max)
    ..value(name: 'unit', value: unit)
    ..value(name: 'families', value: families)
    ..value(name: 'tokens', value: tokens)
    ..value(name: 'rendering', value: rendering)
    ..value(name: 'rawParameter', value: rawParameter);
}
