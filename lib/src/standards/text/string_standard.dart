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

/// A text the app translates, by its key, with the values it takes, written
/// `{"string": "task.count", "arguments": {"count": {"bind": "state.count"}}}`.
final class StringStandard extends StandardValue {
  /// The key of the text, such as `task.save`.
  final String key;

  /// The values the text takes, by name.
  final Map<String, StandardValue> arguments;

  /// The text of [key].
  const StringStandard({required this.key, this.arguments = const <String, StandardValue>{}});

  factory StringStandard._read(JsonReader json) =>
      StringStandard(key: json.string('string'), arguments: StandardValue._map(json.optionalObject('arguments')));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final getter = key;
    if (arguments.isEmpty) return 'Strings.of(context).$getter';
    final values = <String>[
      for (final MapEntry(:key, :value) in arguments.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic)}',
    ];
    return 'Strings.of(context).$getter(${values.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'string': key,
    if (arguments.isNotEmpty) 'arguments': StandardValue._mapJson(arguments),
  };

  @override
  List<StandardValue> get children => arguments.values.toList();

  @override
  void props(ParityProps props) => props
    ..value(name: 'key', value: key)
    ..value(name: 'arguments', value: arguments);
}
