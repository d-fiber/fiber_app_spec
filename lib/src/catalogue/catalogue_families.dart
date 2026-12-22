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
import 'dart:convert';

import 'package:fiber_app_spec/src/catalogue/catalogue_values.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/format/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/spec_format_exception.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:meta/meta.dart';

/// Reads the values of [json] keyed by family, such as `{"mobile": {...}, "web": {...}}`, skipping [skipped] keys.
@internal
Map<PlatformFamily, CatalogueValues> readFamilies(JsonReader json, {List<String> skipped = const <String>[]}) =>
    <PlatformFamily, CatalogueValues>{
      for (final key in json.keys)
        if (!skipped.contains(key)) familyNamed(key, path: json.pathOf(key)): CatalogueValues.read(json.object(key)),
    };

/// [values] as JSON, keyed by the names of the families, in their order.
@internal
Map<String, Object?> familiesJson(Map<PlatformFamily, CatalogueValues> values) => <String, Object?>{
  for (final family in PlatformFamily.values)
    if (values[family] case final value?) family.name: value.toJson(),
};

/// The family named [name], read at [path].
@internal
PlatformFamily familyNamed(String name, {required String path}) =>
    PlatformFamily.byName(name) ??
    (throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: path,
      message: 'expected the name of a family: mobile, desktop or web.',
    ));

/// The version of the catalogue [json], a year, a month and a number, such as `2026.12.1`.
@internal
String readCatalogueVersion(JsonReader json) {
  final version = json.string('version');
  if (!RegExp(r'^[0-9]{4}\.[0-9]{1,2}\.[0-9]+$').hasMatch(version)) {
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: json.pathOf('version'),
      message: 'expected a year, a month and a number, such as "2026.12.1".',
    );
  }
  return version;
}

/// The JSON [text] of a catalogue, decoded.
@internal
Object? decodeCatalogue(String text) {
  try {
    return jsonDecode(text);
  } on FormatException catch (error) {
    throw SpecFormatException(code: SpecErrorCode.wrongType, path: r'$', message: 'not JSON: ${error.message}.');
  }
}

/// The latest of [versions], such as `2026.12.2` of `2026.12.1` and `2026.12.2`, compared number by number.
@internal
String latestVersion(List<String> versions) {
  var latest = versions.first;
  for (final version in versions.skip(1)) {
    final current = version.split('.').map(int.parse).toList();
    final best = latest.split('.').map(int.parse).toList();
    for (var index = 0; index < current.length; index++) {
      if (current[index] != best[index]) {
        if (current[index] > best[index]) latest = version;
        break;
      }
    }
  }
  return latest;
}
