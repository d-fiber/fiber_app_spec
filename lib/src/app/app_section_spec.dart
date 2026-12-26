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

import 'package:fiber_app_spec/src/app/settings/setting_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One section of the settings of an app, such as its icon or its launch screen, which an editor shows as a panel.
///
/// Each setting holds a field written like those of a facet, with what applies it and the native targets it is
/// written to. A section without settings is reserved: its name is kept for a later version.
///
/// ```dart
/// Spec.current.app.sectionNamed('launch')?.settingNamed('background')?.targets;
/// ```
final class AppSectionSpec with Parity {
  /// The name of the section, such as `launch`.
  final String name;

  /// What the section sets, in a sentence.
  final String doc;

  /// The families of devices the section is written for.
  final List<PlatformFamily> families;

  /// Its settings, in their order.
  final List<SettingSpec> settings;

  /// The section [name].
  const AppSectionSpec({
    required this.name,
    required this.families,
    this.doc = '',
    this.settings = const <SettingSpec>[],
  });

  /// Reads a section from the JSON of a description.
  @internal
  factory AppSectionSpec.read(JsonReader json) => AppSectionSpec(
    name: json.string('name'),
    families: json.optionalEnums(key: 'families', values: PlatformFamily.values) ?? (throw json.missing('families')),
    doc: json.optionalString('doc') ?? '',
    settings: json.objects(key: 'fields', read: SettingSpec.read),
  );

  /// Whether the section only keeps its name for a later version.
  bool get isReserved => settings.isEmpty;

  /// The setting named [name], or null when the section has none.
  SettingSpec? settingNamed(String name) => settings.where((setting) => setting.name == name).firstOrNull;

  /// The section as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'families': families.map((family) => family.name).toList(),
    if (doc.isNotEmpty) 'doc': doc,
    'fields': settings.map((setting) => setting.toJson()).toList(),
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'name', value: name)
    ..value(name: 'doc', value: doc)
    ..value(name: 'families', value: families)
    ..value(name: 'settings', value: settings);
}
