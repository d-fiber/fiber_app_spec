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

/// A callback that calls one method of the provider, written
/// `{"action": {"method": "openTask", "isContextPassed": true, "isValuePassed": false}}`.
///
/// The method gets the `BuildContext` when it navigates, and the value the callback gives, such as the new value of a
/// switch, when [isValuePassed].
final class ActionStandard extends StandardValue {
  /// The name of the method of the provider, such as `save`.
  final String method;

  /// Whether the method takes the `BuildContext`, to navigate.
  final bool isContextPassed;

  /// Whether the method takes the value the callback gives.
  final bool isValuePassed;

  /// A call of [method].
  const ActionStandard({required this.method, this.isContextPassed = false, this.isValuePassed = false});

  factory ActionStandard._read(JsonReader json) {
    final action = json.object('action');
    return ActionStandard(
      method: action.string('method'),
      isContextPassed: action.flag('isContextPassed'),
      isValuePassed: action.flag('isValuePassed'),
    );
  }

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final arguments = <String>[if (isContextPassed) 'context', if (isValuePassed) 'value'].join(', ');
    return '(${isValuePassed ? 'value' : ''}) => provider.$method($arguments)';
  }

  @override
  Object toJson() => <String, Object?>{
    'action': <String, Object?>{
      'method': method,
      if (isContextPassed) 'isContextPassed': true,
      if (isValuePassed) 'isValuePassed': true,
    },
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'method', value: method)
    ..value(name: 'isContextPassed', value: isContextPassed)
    ..value(name: 'isValuePassed', value: isValuePassed);
}
