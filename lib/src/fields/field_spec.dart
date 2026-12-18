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

import 'package:fiber_app_spec/src/fields/applier.dart';
import 'package:fiber_app_spec/src/fields/availability.dart';
import 'package:fiber_app_spec/src/fields/field_scope.dart';
import 'package:fiber_app_spec/src/fields/field_unit.dart';
import 'package:fiber_app_spec/src/fields/image_constraints_spec.dart';
import 'package:fiber_app_spec/src/fields/rendering_spec.dart';
import 'package:fiber_app_spec/src/fields/spec_default.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_maps.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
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

  /// The value a new app starts with on every family, unless [standards] gives one for the family.
  final StandardValue? standard;

  /// The value a new app starts with on a family, where it differs from [standard].
  final Map<PlatformFamily, StandardValue> standards;

  /// The parts and groups of the theme whose tokens the field takes, such as `spacing` or `colors.action`, empty
  /// when it takes none.
  final List<String> tokens;

  /// How fiber_app draws the field, or null when it draws it.
  final RenderingSpec? rendering;

  /// How the field works on each platform, for those where it does not fully; a platform left out works fully.
  final Map<HostPlatform, Availability> availability;

  /// What happens instead on each platform whose availability is a fallback or none.
  final Map<HostPlatform, String> fallback;

  /// The oldest version of each platform the field works on, such as `31` for Android; below it, the fallback.
  final Map<HostPlatform, String> minOs;

  /// What applies the field, empty for a field of a facet, which fiber_app draws.
  final List<Applier> appliedBy;

  /// The native targets the field is written to, by the id of each in `AppSpec.targets`.
  final List<String> targets;

  /// Where the field holds, or null for a field of a widget, which holds where the widget is.
  final FieldScope? scope;

  /// What an image the field takes must be, or null when it takes none.
  final ImageConstraintsSpec? image;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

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
    this.standard,
    this.standards = const <PlatformFamily, StandardValue>{},
    this.renamedFrom = const <String>[],
    this.deprecated,
    this.tokens = const <String>[],
    this.rendering,
    this.availability = const <HostPlatform, Availability>{},
    this.fallback = const <HostPlatform, String>{},
    this.minOs = const <HostPlatform, String>{},
    this.appliedBy = const <Applier>[],
    this.targets = const <String>[],
    this.scope,
    this.image,
  });

  /// Reads a field from the JSON of a description.
  @internal
  factory FieldSpec.read(JsonReader json) {
    final type = TypeSpec.parse(json.string('type'), path: json.pathOf('type'));
    return FieldSpec(
      name: json.string('name'),
      type: type,
      doc: json.optionalString('doc') ?? '',
      isRequired: json.flag('isRequired'),
      isPositional: json.flag('isPositional'),
      defaultValue: _readDefault(json, type),
      min: json.optionalNumber('min'),
      max: json.optionalNumber('max'),
      unit: json.optionalEnum('unit', FieldUnit.values),
      families: json.optionalEnums('families', PlatformFamily.values),
      standard: json.has('standard') ? StandardValue.read(json.raw('standard'), path: json.pathOf('standard')) : null,
      standards: _readStandards(json),
      renamedFrom: json.strings('renamedFrom'),
      deprecated: json.optionalString('deprecated'),
      tokens: json.strings('tokens'),
      rendering: switch (json.optionalObject('rendering')) {
        final JsonReader rendering => RenderingSpec.read(rendering),
        null => null,
      },
      availability: readPlatformMap(
        json,
        'availability',
        (map, key) => map.optionalEnum(key, Availability.values) ?? Availability.none,
      ),
      fallback: readPlatformMap(json, 'fallback', (map, key) => map.string(key)),
      minOs: readPlatformMap(json, 'minOs', (map, key) => map.string(key)),
      appliedBy: json.optionalEnums('appliedBy', Applier.values) ?? const <Applier>[],
      targets: json.strings('targets'),
      scope: json.optionalEnum('scope', FieldScope.values),
      image: switch (json.optionalObject('image')) {
        final JsonReader image => ImageConstraintsSpec.read(image),
        null => null,
      },
    );
  }

  /// The value a new app of [family] starts with, or null when the field has none.
  StandardValue? standardFor(PlatformFamily family) => standards[family] ?? standard;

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
    if (families case final value?) 'families': <String>[for (final family in value) family.name],
    if (standard case final value?) 'standard': value.toJson(),
    if (standards.isNotEmpty)
      'standards': <String, Object?>{
        for (final family in PlatformFamily.values)
          if (standards[family] case final value?) family.name: value.toJson(),
      },
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
    if (tokens.isNotEmpty) 'tokens': tokens,
    if (rendering case final value?) 'rendering': value.toJson(),
    if (availability.isNotEmpty) 'availability': platformMapJson(availability, (value) => value.name),
    if (fallback.isNotEmpty) 'fallback': platformMapJson(fallback, (value) => value),
    if (minOs.isNotEmpty) 'minOs': platformMapJson(minOs, (value) => value),
    if (appliedBy.isNotEmpty) 'appliedBy': <String>[for (final applier in appliedBy) applier.name],
    if (targets.isNotEmpty) 'targets': targets,
    if (scope case final value?) 'scope': value.name,
    if (image case final value?) 'image': value.toJson(),
  };

  static Map<PlatformFamily, StandardValue> _readStandards(JsonReader json) {
    final standards = json.optionalObject('standards');
    if (standards == null) return const <PlatformFamily, StandardValue>{};
    return <PlatformFamily, StandardValue>{
      for (final key in standards.keys)
        if (JsonReader.enumNamed(key, PlatformFamily.values) case final family?)
          family: StandardValue.read(standards.raw(key), path: standards.pathOf(key)),
    };
  }

  static SpecDefault? _readDefault(JsonReader json, TypeSpec type) {
    final path = json.pathOf('default');
    return switch (json.raw('default')) {
      null => null,
      final bool value => BoolDefault(value),
      final num value => NumberDefault(value),
      final String value when type is NamedTypeSpec && type.name == 'String' => StringDefault(value),
      final String value => EnumDefault(value),
      final Object value => CodeDefault(JsonReader.at(value, path: path).string('code')),
    };
  }

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('type', type)
    ..value('doc', doc)
    ..value('isRequired', isRequired)
    ..value('isPositional', isPositional)
    ..value('defaultValue', defaultValue)
    ..value('min', min)
    ..value('max', max)
    ..value('unit', unit)
    ..value('families', families)
    ..value('standard', standard)
    ..value('standards', standards)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated)
    ..value('tokens', tokens)
    ..value('rendering', rendering)
    ..value('availability', availability)
    ..value('fallback', fallback)
    ..value('minOs', minOs)
    ..value('appliedBy', appliedBy)
    ..value('targets', targets)
    ..value('scope', scope)
    ..value('image', image);
}

/// The field named [name] among [fields], or null when there is none.
@internal
FieldSpec? fieldIn(List<FieldSpec> fields, String name) {
  for (final field in fields) {
    if (field.name == name) return field;
  }
  return null;
}
