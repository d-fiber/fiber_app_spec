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
import 'package:fiber_app_spec/src/catalogue/standard_merge.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/format/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/spec_format_exception.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// What the catalogue sets for one family of devices: the values of [all] its platforms, and those one platform
/// changes on top of them, such as the track of a switch on iOS.
///
/// A platform takes [all], with what [platforms] gives for it merged in field by field:
///
/// ```json
/// {
///   "all": {"object": {"type": "SwitchStyle", "fields": {...}}},
///   "ios": {"object": {"type": "SwitchStyle", "fields": {...}}}
/// }
/// ```
final class CatalogueValues with Parity {
  /// The values of every platform of the family, or null when only [platforms] give values.
  final ObjectStandard? all;

  /// What a platform changes on top of [all], by platform.
  final Map<HostPlatform, ObjectStandard> platforms;

  /// The values of a family.
  const CatalogueValues({this.all, this.platforms = const <HostPlatform, ObjectStandard>{}});

  /// Reads the values of a family from the JSON of a catalogue, skipping [skipped] keys.
  @internal
  factory CatalogueValues.read(JsonReader json, {List<String> skipped = const <String>[]}) {
    final platforms = <HostPlatform, ObjectStandard>{};
    ObjectStandard? all;
    for (final key in json.keys) {
      if (skipped.contains(key)) continue;
      final value = readObject(json, key);
      if (key == 'all') {
        all = value;
        continue;
      }
      final platform =
          JsonReader.enumNamed(key, HostPlatform.values) ??
          (throw SpecFormatException(
            code: SpecErrorCode.wrongType,
            path: json.pathOf(key),
            message: 'expected "all" or the name of a platform.',
          ));
      platforms[platform] = value;
    }
    return CatalogueValues(all: all, platforms: platforms);
  }

  /// The object at [key] of [json], which must be written `{"object": ...}`.
  @internal
  static ObjectStandard readObject(JsonReader json, String key) {
    final value = StandardValue.read(json.raw(key), path: json.pathOf(key));
    if (value is ObjectStandard) return value;
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: json.pathOf(key),
      message: 'expected an object, written {"object": {"type": ...}}.',
    );
  }

  /// The values of [platform]: [all], with what [platforms] gives for it merged in.
  ObjectStandard? valuesOf(HostPlatform platform) => mergeObjects(all, platforms[platform]);

  /// Whether these values give nothing, neither [all] nor a platform.
  bool get isEmpty => all == null && platforms.isEmpty;

  /// Every object these values write, [all] first, then each platform.
  List<ObjectStandard> get objects => <ObjectStandard>[?all, ...platforms.values];

  /// The values as the JSON of a catalogue writes them.
  Map<String, Object?> toJson() => <String, Object?>{
    if (all case final value?) 'all': value.toJson(),
    for (final platform in HostPlatform.values)
      if (platforms[platform] case final value?) platform.name: value.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value('all', all)
    ..value('platforms', platforms);
}
