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

part of '../standard_value.dart';

/// An object built field by field, such as a facet of a style or the states of a value, written
/// `{"object": {"type": "EffectsFacet", "fields": {"opacity": ...}}}`.
///
/// A style is one: its fields are its facets, each an object whose fields hold values, or `States` and `StateValues`
/// whose fields are the states, so that an editor can change any of them on its own.
final class ObjectStandard extends StandardValue {
  /// The class, such as `SurfaceStyle`, or the class that holds [constructor], such as `MotionSpec`.
  final String type;

  /// The named constructor, such as `themed`, or null for the unnamed one.
  final String? constructor;

  /// The values given without their name, in their order.
  final List<StandardValue> positional;

  /// The values given by name, in the order they are written.
  final Map<String, StandardValue> fields;

  /// An object of [type].
  const ObjectStandard({
    required this.type,
    this.constructor,
    this.positional = const <StandardValue>[],
    this.fields = const <String, StandardValue>{},
  });

  factory ObjectStandard._read(JsonReader json) {
    final object = json.object('object');
    final positional = object.raw('positional') ?? const <Object?>[];
    if (positional is! List<Object?>) {
      throw SpecFormatException(
        code: SpecErrorCode.notAList,
        path: object.pathOf('positional'),
        message: 'expected a list.',
      );
    }
    final fields = object.optionalObject('fields');
    return ObjectStandard(
      type: object.string('type'),
      constructor: object.optionalString('constructor'),
      positional: <StandardValue>[
        for (var index = 0; index < positional.length; index++)
          StandardValue.read(positional[index], path: '${object.pathOf('positional')}[$index]'),
      ],
      fields: <String, StandardValue>{
        if (fields != null)
          for (final key in fields.keys) key: StandardValue.read(fields.raw(key), path: fields.pathOf(key)),
      },
    );
  }

  List<StandardValue> get _values => <StandardValue>[...positional, ...fields.values];

  @override
  bool get isConstant => _values.every((value) => value.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      for (final value in positional)
        value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner),
      for (final MapEntry(:key, :value) in fields.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)}',
    ];
    final name = constructor == null ? type : '$type.$constructor';
    return '${StandardValue._const(this, isInConstant: isInConstant)}$name(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'object': <String, Object?>{
      'type': type,
      if (constructor case final constructor?) 'constructor': constructor,
      if (positional.isNotEmpty) 'positional': <Object>[for (final value in positional) value.toJson()],
      if (fields.isNotEmpty)
        'fields': <String, Object?>{for (final MapEntry(:key, :value) in fields.entries) key: value.toJson()},
    },
  };

  @override
  List<StandardValue> get children => _values;

  @override
  List<ObjectStandard> get objects => <ObjectStandard>[this, ...super.objects];

  @override
  ObjectStandard resolvedFor(HostPlatform platform) => ObjectStandard(
    type: type,
    constructor: constructor,
    positional: <StandardValue>[for (final value in positional) value.resolvedFor(platform)],
    fields: <String, StandardValue>{
      for (final MapEntry(:key, :value) in fields.entries) key: value.resolvedFor(platform),
    },
  );

  @override
  ObjectStandard wrappedFor(PlatformFamily family) => ObjectStandard(
    type: type,
    constructor: constructor,
    positional: <StandardValue>[for (final value in positional) value.wrappedFor(family)],
    fields: <String, StandardValue>{for (final MapEntry(:key, :value) in fields.entries) key: value.wrappedFor(family)},
  );

  @override
  void props(ParityProps props) => props
    ..value(name: 'type', value: type)
    ..value(name: 'constructor', value: constructor)
    ..value(name: 'positional', value: positional)
    ..value(name: 'fields', value: fields);
}
