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

/// A value for each class of width of the window, written `{"responsive": {"compact": 16, "expanded": 24}}`.
///
/// A class without a value takes the one of the class below it.
final class ResponsiveStandard extends StandardValue {
  /// The classes of width, from the narrowest.
  static const List<String> sizeClasses = <String>['compact', 'medium', 'expanded', 'large', 'extraLarge'];

  /// The value of each class, by class; `compact` is required.
  final Map<String, StandardValue> values;

  /// The values of each class.
  const ResponsiveStandard(this.values);

  factory ResponsiveStandard._read(JsonReader json) {
    final responsive = json.object('responsive');
    if (!responsive.has('compact')) throw responsive.missing('compact');
    return ResponsiveStandard(<String, StandardValue>{
      for (final key in sizeClasses)
        if (responsive.has(key)) key: StandardValue.read(json: responsive.raw(key), path: responsive.pathOf(key)),
    });
  }

  @override
  bool get isConstant => values.values.every((value) => value.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      for (final MapEntry(:key, :value) in values.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)}',
    ];
    return '${StandardValue._const(value: this, isInConstant: isInConstant)}Responsive(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{'responsive': StandardValue._mapJson(values)};

  @override
  List<StandardValue> get children => values.values.toList();

  @override
  void props(ParityProps props) => props.value(name: 'values', value: values);
}
