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

/// A linear, radial or sweep gradient of colors, written
/// `{"gradient": {"kind": "linear", "colors": [...], "stops": [0, 1], "fields": {"begin": {"code": "..."}}}}`.
///
/// [fields] hold the other arguments of its Flutter class, such as `begin` and `end`, `center` and `radius`, or
/// `startAngle` and `endAngle`, and `tileMode`.
final class GradientStandard extends StandardValue {
  /// The kinds of gradients.
  static const List<String> kinds = <String>['linear', 'radial', 'sweep'];

  /// The kind, one of [kinds].
  final String kind;

  /// The colors, in their order, each a color or a token.
  final List<StandardValue> colors;

  /// Where each color sits, from 0 to 1, or empty to spread them evenly.
  final List<num> stops;

  /// The other arguments, by name.
  final Map<String, StandardValue> fields;

  /// A gradient of [kind] through [colors].
  const GradientStandard({
    required this.kind,
    required this.colors,
    this.stops = const <num>[],
    this.fields = const <String, StandardValue>{},
  });

  factory GradientStandard._read(JsonReader json) {
    final gradient = json.object('gradient');
    final kind = gradient.string('kind');
    if (!kinds.contains(kind)) {
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: gradient.pathOf('kind'),
        message: 'expected one of ${kinds.join(', ')}.',
      );
    }
    final stops = gradient.raw('stops') ?? const <Object?>[];
    if (stops is! List<Object?> || stops.any((stop) => stop is! num)) {
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: gradient.pathOf('stops'),
        message: 'expected a list of numbers.',
      );
    }
    return GradientStandard(
      kind: kind,
      colors: StandardValue._list(json: gradient, key: 'colors'),
      stops: stops.map((stop) => stop! as num).toList(),
      fields: StandardValue._map(gradient.optionalObject('fields')),
    );
  }

  @override
  bool get isConstant => colors.every((color) => color.isConstant) && fields.values.every((value) => value.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      'colors: <Color>[${colors.map((color) => color.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)).join(', ')}]',
      if (stops.isNotEmpty) 'stops: <double>[${stops.map(StandardValue._number).join(', ')}]',
      for (final MapEntry(:key, :value) in fields.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)}',
    ];
    final name = '${kind[0].toUpperCase()}${kind.substring(1)}Gradient';
    return '${StandardValue._const(value: this, isInConstant: isInConstant)}$name(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'gradient': <String, Object?>{
      'kind': kind,
      'colors': colors.map((color) => color.toJson()).toList(),
      if (stops.isNotEmpty) 'stops': stops,
      if (fields.isNotEmpty) 'fields': StandardValue._mapJson(fields),
    },
  };

  @override
  List<StandardValue> get children => <StandardValue>[...colors, ...fields.values];

  @override
  void props(ParityProps props) => props
    ..value(name: 'kind', value: kind)
    ..value(name: 'colors', value: colors)
    ..value(name: 'stops', value: stops)
    ..value(name: 'fields', value: fields);
}
