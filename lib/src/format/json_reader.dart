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

import 'package:fiber_spec/src/format/spec_error_code.dart';
import 'package:fiber_spec/src/format/spec_format_exception.dart';
import 'package:meta/meta.dart';

/// A JSON object read key by key, which names the path of each fault.
@internal
final class JsonReader {
  /// The path of this object, such as `$.facets[2]`.
  final String path;

  final Map<String, Object?> _map;

  /// The root object of a description.
  factory JsonReader.root(Object? json) => JsonReader.at(json, path: r'$');

  /// The object [json] found at [path].
  factory JsonReader.at(Object? json, {required String path}) {
    if (json is! Map<String, Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAnObject, path: path, message: 'expected an object.');
    }
    return JsonReader._(json, path);
  }

  JsonReader._(this._map, this.path);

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
  String? optionalString(String key) => _typed<String>(key, 'a text');

  /// The whole number at [key], which must be there.
  int integer(String key) => _typed<int>(key, 'a whole number') ?? (throw missing(key));

  /// The number at [key], or null when it is absent.
  num? optionalNumber(String key) => _typed<num>(key, 'a number');

  /// The flag at [key], false when it is absent.
  bool flag(String key) => _typed<bool>(key, 'true or false') ?? false;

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
  List<T> objects<T>(String key, T Function(JsonReader json) read) {
    final items = _list(key);
    return <T>[
      for (var index = 0; index < items.length; index++)
        read(JsonReader.at(items[index], path: '${pathOf(key)}[$index]')),
    ];
  }

  /// The object at [key], which must be there.
  JsonReader object(String key) => has(key) ? JsonReader.at(_map[key], path: pathOf(key)) : throw missing(key);

  /// The object at [key], or null when it is absent.
  JsonReader? optionalObject(String key) => has(key) ? object(key) : null;

  /// The value of [values] named by the text at [key], or null when the key is absent.
  T? optionalEnum<T extends Enum>(String key, List<T> values) {
    final name = optionalString(key);
    if (name == null) return null;
    return enumAt(name, values, path: pathOf(key));
  }

  /// The values of [values] named by the texts at [key], or null when the key is absent.
  List<T>? optionalEnums<T extends Enum>(String key, List<T> values) {
    if (!has(key)) return null;
    final names = strings(key);
    return <T>[
      for (var index = 0; index < names.length; index++) enumAt(names[index], values, path: '${pathOf(key)}[$index]'),
    ];
  }

  /// The error of a key that must be there.
  SpecFormatException missing(String key) =>
      SpecFormatException(code: SpecErrorCode.missingKey, path: pathOf(key), message: 'the key is required.');

  /// The value of [values] named [name], found at [path].
  static T enumAt<T extends Enum>(String name, List<T> values, {required String path}) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    throw SpecFormatException(
      code: SpecErrorCode.unknownName,
      path: path,
      message: '"$name" is not one of ${values.map((value) => value.name).join(', ')}.',
    );
  }

  List<Object?> _list(String key) {
    if (!has(key)) return const <Object?>[];
    final value = _map[key];
    if (value is! List<Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAList, path: pathOf(key), message: 'expected a list.');
    }
    return value;
  }

  T? _typed<T>(String key, String expected) {
    final value = _map[key];
    if (value == null || value is T) return value as T?;
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: pathOf(key),
      message: 'expected $expected, found ${value.runtimeType}.',
    );
  }
}
