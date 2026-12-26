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

import 'package:fiber_app_spec/src/format/errors/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/errors/spec_format_exception.dart';
import 'package:meta/meta.dart';

/// A JSON object read key by key, which names the path of each fault.
@internal
final class JsonReader {
  /// The path of this object, such as `$.facets[2]`.
  final String path;
  final Map<String, Object?> _map;

  /// The root object of a description.
  factory JsonReader.root(Object? json) => JsonReader.at(json: json, path: r'$');

  /// The object [json] found at [path].
  factory JsonReader.at({required Object? json, required String path}) {
    if (json is! Map<String, Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAnObject, path: path, message: 'expected an object.');
    }
    return JsonReader._(map: json, path: path);
  }

  JsonReader._({required Map<String, Object?> map, required this.path}) : _map = map;

  /// The path of [key] in this object.
  String pathOf(String key) => '$path.$key';

  /// Whether this object has [key].
  bool has(String key) => _map.containsKey(key);

  /// The keys of the object, in their order.
  List<String> get keys => _map.keys.toList();

  /// The raw value of [key], or null when it is absent.
  Object? raw(String key) => _map[key];

  /// The text at [key], which must be there.
  String string(String key) => optionalString(key) ?? (throw missing(key));

  /// The text at [key], or null when it is absent.
  String? optionalString(String key) => _typed<String>(key: key, expected: 'a text');

  /// The whole number at [key], which must be there.
  int integer(String key) => _typed<int>(key: key, expected: 'a whole number') ?? (throw missing(key));

  /// The number at [key], or null when it is absent.
  num? optionalNumber(String key) => _typed<num>(key: key, expected: 'a number');

  /// The flag at [key], false when it is absent.
  bool flag(String key) => _typed<bool>(key: key, expected: 'true or false') ?? false;

  /// The texts at [key], empty when the key is absent.
  List<String> strings(String key) {
    final items = _list(key);
    return <String>[
      for (var index = 0; index < items.length; index++)
        if (items[index] case final String text)
          text
        else
          throw SpecFormatException(
            code: SpecErrorCode.wrongType,
            path: '${pathOf(key)}[$index]',
            message: 'expected a text.',
          ),
    ];
  }

  /// The objects at [key], each read by [read], empty when the key is absent.
  List<T> objects<T>({required String key, required T Function(JsonReader json) read}) {
    final items = _list(key);
    return <T>[
      for (var index = 0; index < items.length; index++)
        read(JsonReader.at(json: items[index], path: '${pathOf(key)}[$index]')),
    ];
  }

  /// The object at [key], which must be there.
  JsonReader object(String key) => has(key) ? JsonReader.at(json: _map[key], path: pathOf(key)) : throw missing(key);

  /// The object at [key], or null when it is absent.
  JsonReader? optionalObject(String key) => has(key) ? object(key) : null;

  /// The value of the enum named at [key] among [values], or null when the key is missing or names a value this
  /// version of the package does not know, which a newer description may add.
  T? optionalEnum<T extends Enum>({required String key, required List<T> values}) {
    final name = optionalString(key);
    return name == null ? null : enumNamed(name: name, values: values);
  }

  /// The values of the enum named at [key] among [values], skipping those this version of the package does not know,
  /// or null when the key is missing.
  List<T>? optionalEnums<T extends Enum>({required String key, required List<T> values}) {
    if (!has(key)) return null;
    return <T>[for (final name in strings(key)) ?enumNamed(name: name, values: values)];
  }

  SpecFormatException missing(String key) =>
      SpecFormatException(code: SpecErrorCode.missingKey, path: pathOf(key), message: 'the key is required.');

  /// The value named [name] among [values], or null when there is none.
  static T? enumNamed<T extends Enum>({required String name, required List<T> values}) =>
      values.where((value) => value.name == name).firstOrNull;

  List<Object?> _list(String key) {
    if (!has(key)) return const <Object?>[];
    final value = _map[key];
    if (value is! List<Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAList, path: pathOf(key), message: 'expected a list.');
    }
    return value;
  }

  T? _typed<T>({required String key, required String expected}) {
    final value = _map[key];
    if (value == null || value is T) return value as T?;
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: pathOf(key),
      message: 'expected $expected, found ${value.runtimeType}.',
    );
  }
}
