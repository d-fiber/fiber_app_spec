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

/// A value of an enum, such as `FontFamily.inter`, written `{"enum": "FontFamily.inter"}`.
final class EnumStandard extends StandardValue {
  /// The enum, such as `FontFamily`.
  final String type;

  /// The name of the value, such as `inter`.
  final String value;

  /// The value [value] of [type].
  const EnumStandard({required this.type, required this.value});

  factory EnumStandard._read(JsonReader json) {
    final text = json.string('enum');
    final dot = text.indexOf('.');
    if (dot <= 0 || dot == text.length - 1) {
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: json.pathOf('enum'),
        message: 'expected an enum and its value, such as "FontFamily.inter".',
      );
    }
    return EnumStandard(type: text.substring(0, dot), value: text.substring(dot + 1));
  }

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '$type.$value';

  @override
  Object toJson() => <String, Object?>{'enum': '$type.$value'};

  @override
  void props(ParityProps props) => props
    ..value(name: 'type', value: type)
    ..value(name: 'value', value: value);
}
