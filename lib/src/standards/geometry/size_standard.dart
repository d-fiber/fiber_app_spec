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

/// A width and a height in logical pixels, written `{"size": {"width": 1280, "height": 800}}`.
final class SizeStandard extends StandardValue {
  /// The width.
  final num width;

  /// The height.
  final num height;

  /// A size of [width] by [height].
  const SizeStandard({required this.width, required this.height});

  factory SizeStandard._read(JsonReader json) {
    final size = json.object('size');
    return SizeStandard(
      width: size.optionalNumber('width') ?? (throw size.missing('width')),
      height: size.optionalNumber('height') ?? (throw size.missing('height')),
    );
  }

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(value: this, isInConstant: isInConstant)}Size(${StandardValue._number(width)}, '
      '${StandardValue._number(height)})';

  @override
  Object toJson() => <String, Object?>{
    'size': <String, Object?>{'width': width, 'height': height},
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'width', value: width)
    ..value(name: 'height', value: height);
}
