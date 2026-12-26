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

/// Several values of one enum, such as the orientations an app allows, written
/// `{"enumSet": {"type": "Orientation", "values": ["portrait", "landscape"]}}`.
final class EnumSetStandard extends StandardValue {
  /// The enum, such as `Orientation`.
  final String type;

  /// The values, without repeats, in their order.
  final List<String> values;

  /// The [values] of [type].
  const EnumSetStandard({required this.type, required this.values});

  factory EnumSetStandard._read(JsonReader json) {
    final set = json.object('enumSet');
    return EnumSetStandard(type: set.string('type'), values: set.strings('values'));
  }

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(value: this, isInConstant: isInConstant)}<$type>[${values.map((value) => '$type.$value').join(', ')}]';

  @override
  Object toJson() => <String, Object?>{
    'enumSet': <String, Object?>{'type': type, 'values': values},
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'type', value: type)
    ..value(name: 'values', value: values);
}
