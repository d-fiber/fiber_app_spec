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

/// A style of text, written `{"font": {"size": 16, "weight": 400, "lineHeight": 24, "letterSpacing": 0}}`.
final class FontStandard extends StandardValue {
  /// The size of the letters.
  final num size;

  /// The weight of the letters, from 100 to 900.
  final int weight;

  /// The height of a line, in the unit of [size].
  final num lineHeight;

  /// The space added between letters.
  final num letterSpacing;

  /// A style of text of [size] and [weight].
  const FontStandard({required this.size, required this.weight, required this.lineHeight, required this.letterSpacing});

  factory FontStandard._read(JsonReader json) {
    final font = json.object('font');
    return FontStandard(
      size: font.optionalNumber('size') ?? (throw font.missing('size')),
      weight: font.integer('weight'),
      lineHeight: font.optionalNumber('lineHeight') ?? (throw font.missing('lineHeight')),
      letterSpacing: font.optionalNumber('letterSpacing') ?? 0,
    );
  }

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    const number = StandardValue._number;
    final font =
        'size: ${number(size)}, weight: FontWeight.w$weight, height: ${number(lineHeight)} / ${number(size)}, '
        'letterSpacing: ${number(letterSpacing)}';
    return 'const Font($font).style';
  }

  @override
  Object toJson() => <String, Object?>{
    'font': <String, Object?>{'size': size, 'weight': weight, 'lineHeight': lineHeight, 'letterSpacing': letterSpacing},
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'size', value: size)
    ..value(name: 'weight', value: weight)
    ..value(name: 'lineHeight', value: lineHeight)
    ..value(name: 'letterSpacing', value: letterSpacing);
}
