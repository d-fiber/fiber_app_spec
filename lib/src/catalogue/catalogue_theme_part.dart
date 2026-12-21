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
import 'package:fiber_app_spec/src/catalogue/catalogue_families.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// The values the catalogue gives one part of the theme, such as `spacing`, by family, each named by its path in
/// the part: `small` for a field of the part, `action.primary` for a field of a group.
///
/// ```json
/// "colors": {"mobile": {"action.primary": {"color": {"light": "#FF007AFF", "dark": "#FF0A84FF"}}}}
/// ```
final class CatalogueThemePart with Parity {
  /// The values, by family, then by their path in the part.
  final Map<PlatformFamily, Map<String, StandardValue>> families;

  /// The values of a part.
  const CatalogueThemePart(this.families);

  /// Reads the values of a part from the JSON of a catalogue.
  @internal
  factory CatalogueThemePart.read(JsonReader json) => CatalogueThemePart(<PlatformFamily, Map<String, StandardValue>>{
    for (final name in json.keys) familyNamed(name, path: json.pathOf(name)): _values(json.object(name)),
  });

  static Map<String, StandardValue> _values(JsonReader json) => <String, StandardValue>{
    for (final key in json.keys) key: StandardValue.read(json.raw(key), path: json.pathOf(key)),
  };

  /// The value at [path] in the part for [family], such as `action.primary`, or null when the catalogue gives none.
  StandardValue? valueOf(String path, PlatformFamily family) => families[family]?[path];

  /// The part as the JSON of a catalogue writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    for (final family in PlatformFamily.values)
      if (families[family] case final values?)
        family.name: <String, Object?>{for (final MapEntry(:key, :value) in values.entries) key: value.toJson()},
  };

  @override
  void props(ParityProps props) => props.value('families', families);
}
