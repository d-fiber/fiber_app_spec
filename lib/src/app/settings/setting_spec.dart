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

import 'package:fiber_app_spec/src/app/settings/applier.dart';
import 'package:fiber_app_spec/src/app/settings/field_scope.dart';
import 'package:fiber_app_spec/src/app/settings/images/image_constraints_spec.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/availability.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_maps.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One setting of an app, such as its icon or the background of its launch screen: a [field] with what applies it,
/// where it holds and how it works on each platform.
///
/// The JSON of a description writes it as one object, the keys of the field and those of the setting side by side:
///
/// ```dart
/// final background = Spec.current.app.sectionNamed('launch')!.settingNamed('background')!;
/// background.field.type.source; // 'Color'
/// background.targets; // ['android.launch', 'ios.launch']
/// ```
final class SettingSpec with Parity {
  /// The field the setting holds: its name, type, doc and bounds.
  final FieldSpec field;

  /// How the setting works on each platform, for those where it does not fully; a platform left out works fully.
  final Map<HostPlatform, Availability> availability;

  /// What happens instead on each platform whose availability is a fallback or none.
  final Map<HostPlatform, String> fallback;

  /// The oldest version of each platform the setting works on, such as `31` for Android; below it, the fallback.
  final Map<HostPlatform, String> minOs;

  /// What applies the setting.
  final List<Applier> appliedBy;

  /// The native targets the setting is written to, by the id of each in `AppSpec.targets`.
  final List<String> targets;

  /// Where the setting holds, or null when the description does not say.
  final FieldScope? scope;

  /// What an image the setting takes must be, or null when it takes none.
  final ImageConstraintsSpec? image;

  /// The setting that holds [field].
  const SettingSpec({
    required this.field,
    this.availability = const <HostPlatform, Availability>{},
    this.fallback = const <HostPlatform, String>{},
    this.minOs = const <HostPlatform, String>{},
    this.appliedBy = const <Applier>[],
    this.targets = const <String>[],
    this.scope,
    this.image,
  });

  /// Reads a setting from the JSON of a description.
  @internal
  factory SettingSpec.read(JsonReader json) => SettingSpec(
    field: FieldSpec.read(json),
    availability: readPlatformMap(
      json: json,
      key: 'availability',
      read: (map, key) => map.optionalEnum(key: key, values: Availability.values) ?? Availability.none,
    ),
    fallback: readPlatformMap(json: json, key: 'fallback', read: (map, key) => map.string(key)),
    minOs: readPlatformMap(json: json, key: 'minOs', read: (map, key) => map.string(key)),
    appliedBy: json.optionalEnums(key: 'appliedBy', values: Applier.values) ?? const <Applier>[],
    targets: json.strings('targets'),
    scope: json.optionalEnum(key: 'scope', values: FieldScope.values),
    image: switch (json.optionalObject('image')) {
      final JsonReader image => ImageConstraintsSpec.read(image),
      null => null,
    },
  );

  /// The name of the setting, that of its [field].
  String get name => field.name;

  /// The setting as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    ...field.toJson(),
    if (availability.isNotEmpty) 'availability': platformMapJson(map: availability, write: (value) => value.name),
    if (fallback.isNotEmpty) 'fallback': platformMapJson(map: fallback, write: (value) => value),
    if (minOs.isNotEmpty) 'minOs': platformMapJson(map: minOs, write: (value) => value),
    if (appliedBy.isNotEmpty) 'appliedBy': appliedBy.map((applier) => applier.name).toList(),
    if (targets.isNotEmpty) 'targets': targets,
    if (scope case final value?) 'scope': value.name,
    if (image case final value?) 'image': value.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'field', value: field)
    ..value(name: 'availability', value: availability)
    ..value(name: 'fallback', value: fallback)
    ..value(name: 'minOs', value: minOs)
    ..value(name: 'appliedBy', value: appliedBy)
    ..value(name: 'targets', value: targets)
    ..value(name: 'scope', value: scope)
    ..value(name: 'image', value: image);
}
