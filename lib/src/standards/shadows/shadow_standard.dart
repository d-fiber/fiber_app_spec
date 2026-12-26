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

/// One shadow of a [ShadowsStandard].
final class ShadowStandard with Parity {
  /// The color of the shadow, a token or a color.
  final StandardValue color;

  /// How far the shadow goes to the right.
  final num x;

  /// How far the shadow goes down.
  final num y;

  /// How much the shadow is blurred.
  final num blur;

  /// How much the shadow grows before it is blurred.
  final num spread;

  /// A shadow of [color], moved by [x] and [y].
  const ShadowStandard({required this.color, this.x = 0, this.y = 0, this.blur = 0, this.spread = 0});

  factory ShadowStandard._read(JsonReader json) => ShadowStandard(
    color: StandardValue.read(json: json.raw('color') ?? (throw json.missing('color')), path: json.pathOf('color')),
    x: json.optionalNumber('x') ?? 0,
    y: json.optionalNumber('y') ?? 0,
    blur: json.optionalNumber('blur') ?? 0,
    spread: json.optionalNumber('spread') ?? 0,
  );

  String _dartSource({required TokenResolver tokens, required bool isThemeStatic}) {
    const number = StandardValue._number;
    return <String>[
      'color: ${color.dartSource(tokens: tokens, isThemeStatic: isThemeStatic)}',
      'offset: const Offset(${number(x)}, ${number(y)})',
      if (blur != 0) 'blurRadius: ${number(blur)}',
      if (spread != 0) 'spreadRadius: ${number(spread)}',
    ].join(', ');
  }

  Map<String, Object?> _toJson() => <String, Object?>{
    'color': color.toJson(),
    if (x != 0) 'x': x,
    if (y != 0) 'y': y,
    if (blur != 0) 'blur': blur,
    if (spread != 0) 'spread': spread,
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'color', value: color)
    ..value(name: 'x', value: x)
    ..value(name: 'y', value: y)
    ..value(name: 'blur', value: blur)
    ..value(name: 'spread', value: spread);
}
