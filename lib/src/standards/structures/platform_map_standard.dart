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

/// A value written once per platform of a family in its widget catalogue, such as the scale of a pressed button,
/// written `{"android": 0.96, "ios": 0.96}` in `mobile` and `{"macos": 1, "windows": 1, "linux": 1}` in `desktop`.
///
/// Each value the user can set is written for every platform of the family, even when they are the same, so that
/// each platform can change it on its own. The map is put around each value that is not an object nor a list: a
/// number, a token, a color, a font and the others. `{"all": ...}` is not a platform map: it names no platform, and
/// `FamilyCatalogue.problemsAgainst` finds it:
///
/// ```json
/// "scale": {"android": 0.96, "ios": 0.96},
/// "radius": {"android": {"token": "radii.medium"}, "ios": {"token": "radii.large"}}
/// ```
///
/// [resolvedFor] gives the value of one platform, and [wrappedFor] writes a value for every platform of a family.
final class PlatformMapStandard extends StandardValue {
  /// The value of each platform, by the name of the platform, such as `android`, in the order they are written.
  ///
  /// A key that is not the name of a platform, such as `all`, is kept as it is read so that it can be found and named.
  final Map<String, StandardValue> values;

  /// The values [values], by platform.
  const PlatformMapStandard(this.values);

  factory PlatformMapStandard._read(JsonReader json) => PlatformMapStandard(StandardValue._map(json));

  static bool _isPlatformMap(Map<String, Object?> map) =>
      map.keys.any((key) => key == 'all' || JsonReader.enumNamed(name: key, values: HostPlatform.values) != null);

  /// The value of [platform], or null when the map gives none.
  StandardValue? valueOn(HostPlatform platform) => values[platform.name];

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      throw UnsupportedError('A value per platform is written as Dart once resolvedFor one platform.');

  @override
  Object toJson() => StandardValue._mapJson(values);

  @override
  List<StandardValue> get children => values.values.toList();

  @override
  void props(ParityProps props) => props.value(name: 'values', value: values);
}
