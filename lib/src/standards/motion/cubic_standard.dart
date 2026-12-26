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

/// A cubic easing curve through its two control points, written `{"cubic": [0.2, 0, 0, 1]}`.
final class CubicStandard extends StandardValue {
  /// The horizontal position of the first control point.
  final num x1;

  /// The vertical position of the first control point.
  final num y1;

  /// The horizontal position of the second control point.
  final num x2;

  /// The vertical position of the second control point.
  final num y2;

  /// The curve through ([x1], [y1]) and ([x2], [y2]).
  const CubicStandard({required this.x1, required this.y1, required this.x2, required this.y2});

  factory CubicStandard._read(JsonReader json) {
    final points = json.raw('cubic');
    if (points is List<Object?> && points.length == 4 && points.every((point) => point is num)) {
      return CubicStandard(x1: points[0]! as num, y1: points[1]! as num, x2: points[2]! as num, y2: points[3]! as num);
    }
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: json.pathOf('cubic'),
      message: 'expected the four numbers of the control points.',
    );
  }

  List<num> get _points => <num>[x1, y1, x2, y2];

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(value: this, isInConstant: isInConstant)}Cubic(${_points.map(StandardValue._number).join(', ')})';

  @override
  Object toJson() => <String, Object?>{'cubic': _points};

  @override
  void props(ParityProps props) => props
    ..value(name: 'x1', value: x1)
    ..value(name: 'y1', value: y1)
    ..value(name: 'x2', value: x2)
    ..value(name: 'y2', value: y2);
}
