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

import 'package:fiber_app_spec/src/app/app_section_spec.dart';
import 'package:fiber_app_spec/src/app/targets/native_target_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/values/enums/enum_spec.dart';
import 'package:fiber_app_spec/src/values/value_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// The settings of the shell of an app: its icon, its launch screen, its orientation, its page on the web, the texts
/// of its permissions, and later its window and its menus.
///
/// Like the facets, the description lists the settings that exist; the values of a project live in its `.forge`
/// file, and the Fiber CLI and Fiber Forge write them into the [targets]:
///
/// ```dart
/// for (final section in Spec.current.app.sections) {
///   print('${section.name}: ${section.fields.length} settings');
/// }
/// ```
final class AppSpec with Parity {
  /// The sections, in the order an editor shows them.
  final List<AppSectionSpec> sections;

  /// The native targets the settings are written to.
  final List<NativeTargetSpec> targets;

  /// The types only the settings take, such as `ImageRef`, apart from those of fiber_app.
  final List<ValueSpec> values;

  /// The enums only the settings take, such as `LaunchHandoff`, apart from those of fiber_app.
  final List<EnumSpec> enums;

  /// The settings of [sections], written to [targets].
  const AppSpec({
    this.sections = const <AppSectionSpec>[],
    this.targets = const <NativeTargetSpec>[],
    this.values = const <ValueSpec>[],
    this.enums = const <EnumSpec>[],
  });

  /// Reads the settings from the JSON of a description.
  @internal
  factory AppSpec.read(JsonReader json) => AppSpec(
    sections: json.objects('sections', AppSectionSpec.read),
    targets: <NativeTargetSpec>[...json.objects('targets', NativeTargetSpec.read).nonNulls],
    values: json.objects('values', ValueSpec.read),
    enums: json.objects('enums', EnumSpec.read),
  );

  /// Whether the description has no setting of the app yet.
  bool get isEmpty => sections.isEmpty && targets.isEmpty && values.isEmpty && enums.isEmpty;

  /// The section named [name], such as `icon`, or null when there is none.
  AppSectionSpec? sectionNamed(String name) => sections.where((section) => section.name == name).firstOrNull;

  /// The target whose id is [id], or null when there is none.
  NativeTargetSpec? targetNamed(String id) {
    for (final target in targets) {
      if (target.id == id) return target;
    }
    return null;
  }

  /// The settings as the JSON of a description writes them.
  Map<String, Object?> toJson() => <String, Object?>{
    'sections': <Map<String, Object?>>[for (final section in sections) section.toJson()],
    'targets': <Map<String, Object?>>[for (final target in targets) target.toJson()],
    if (values.isNotEmpty) 'values': <Map<String, Object?>>[for (final value in values) value.toJson()],
    if (enums.isNotEmpty) 'enums': <Map<String, Object?>>[for (final value in enums) value.toJson()],
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'sections', value: sections)
    ..value(name: 'targets', value: targets)
    ..value(name: 'values', value: values)
    ..value(name: 'enums', value: enums);
}
