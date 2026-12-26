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

import 'package:fiber_app_spec/src/format/errors/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/errors/spec_format_exception.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:meta/meta.dart';

/// The family named [name], read at [path].
@internal
PlatformFamily familyNamed({required String name, required String path}) =>
    PlatformFamily.values.asNameMap()[name] ??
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

/// The platforms of the catalogue [json] of [family], which must be those [HostPlatform.keysOf] gives, in their order.
@internal
List<HostPlatform> readCataloguePlatforms({required JsonReader json, required PlatformFamily family}) {
  final expected = HostPlatform.keysOf(family);
  if (!json.has('platforms')) throw json.missing('platforms');
  final names = json.strings('platforms');
  if (names.join(',') != expected.map((platform) => platform.name).join(',')) {
    final list = expected.map((platform) => '"${platform.name}"').join(', ');
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: json.pathOf('platforms'),
      message: 'expected the platforms of ${family.name}, [$list].',
    );
  }
  return expected;
}

/// The object [json] holds at `object`, a style or a raw widget written `{"object": {"type": ...}}`, beside the keys
/// of [skipped] and nothing else.
@internal
ObjectStandard readCatalogueObject({required JsonReader json, List<String> skipped = const <String>[]}) {
  for (final key in json.keys) {
    if (key != 'object' && !skipped.contains(key)) {
      final keys = <String>[...skipped, 'object'].map((name) => '"$name"').join(', ');
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: json.pathOf(key),
        message: 'expected only $keys: the values of every platform are written inside the object.',
      );
    }
  }
  if (!json.has('object')) throw json.missing('object');
  return StandardValue.read(json: <String, Object?>{'object': json.raw('object')}, path: json.path) as ObjectStandard;
}
