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

import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One section of the settings of an app, such as its icon or its launch screen, which an editor shows as a panel.
///
/// Its fields are written like those of a facet, with what applies them and the native targets they are written to.
/// A section without fields is reserved: its name is kept for a later version.
///
/// ```dart
/// Spec.current.app.sectionNamed('launch')?.fieldNamed('background')?.targets;
/// ```
final class AppSectionSpec with Parity {
  /// The name of the section, such as `launch`.
  final String name;

  /// What the section sets, in a sentence.
  final String doc;

  /// The families of devices the section is written for.
  final List<PlatformFamily> families;

  /// Its settings.
  final List<FieldSpec> fields;

  /// The names the entry had before, the latest last, such as `WindowFacet` for the window.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The section [name].
  const AppSectionSpec({
    required this.name,
    required this.families,
    this.doc = '',
    this.fields = const <FieldSpec>[],
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a section from the JSON of a description.
  @internal
  factory AppSectionSpec.read(JsonReader json) => AppSectionSpec(
    name: json.string('name'),
    families: json.optionalEnums('families', PlatformFamily.values) ?? (throw json.missing('families')),
    doc: json.optionalString('doc') ?? '',
    fields: json.objects('fields', FieldSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// Whether the section only keeps its name for a later version.
  bool get isReserved => fields.isEmpty;

  /// The field named [name], or null when the section has none.
  FieldSpec? fieldNamed(String name) => fieldIn(fields, name);

  /// The section as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'families': <String>[for (final family in families) family.name],
    if (doc.isNotEmpty) 'doc': doc,
    'fields': <Map<String, Object?>>[for (final field in fields) field.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('doc', doc)
    ..value('families', families)
    ..value('fields', fields)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
