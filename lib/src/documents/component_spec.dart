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

import 'package:fiber_app_spec/src/documents/node_spec.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/widgets/slot_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_variants_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// A component built from the widgets of the description: its parameters, its slots, its variants and the tree of
/// nodes it draws.
///
/// The tree reads the parameters of the component through `BindStandard`, such as `{"bind": "label"}`, so that each
/// instance shows its own values. A view will be written the same way, its tree bound to its provider:
///
/// ```dart
/// final row = Spec.current.componentNamed('TaskRow')!;
/// row.tree.nodes.map((node) => node.widget ?? node.component); // Pressable, Text, ...
/// ```
final class ComponentSpec with Parity {
  /// The name of the component, such as `TaskRow`.
  final String name;

  /// What the component is for, in a sentence.
  final String doc;

  /// The families of devices the component is written for.
  final List<PlatformFamily> families;

  /// The parameters that say what the component shows, such as its title.
  final List<FieldSpec> content;

  /// Its other parameters, such as its callbacks.
  final List<FieldSpec> parameters;

  /// The places that take other widgets.
  final List<SlotSpec> slots;

  /// The axes its variants change along, or null when it has none.
  final WidgetVariantsSpec? variants;

  /// The tree it draws.
  final NodeSpec tree;

  /// The names the entry had before, the latest last, so that a document written with an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The component [name] that draws [tree].
  const ComponentSpec({
    required this.name,
    required this.families,
    required this.tree,
    this.doc = '',
    this.content = const <FieldSpec>[],
    this.parameters = const <FieldSpec>[],
    this.slots = const <SlotSpec>[],
    this.variants,
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a component from the JSON of a description.
  @internal
  factory ComponentSpec.read(JsonReader json) => ComponentSpec(
    name: json.string('name'),
    families: json.optionalEnums('families', PlatformFamily.values) ?? (throw json.missing('families')),
    tree: NodeSpec.read(json.object('tree')),
    doc: json.optionalString('doc') ?? '',
    content: json.objects('content', FieldSpec.read),
    parameters: json.objects('parameters', FieldSpec.read),
    slots: json.objects('slots', SlotSpec.read),
    variants: switch (json.optionalObject('variants')) {
      final JsonReader variants => WidgetVariantsSpec.read(variants),
      null => null,
    },
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// The component as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'families': <String>[for (final family in families) family.name],
    if (doc.isNotEmpty) 'doc': doc,
    if (content.isNotEmpty) 'content': <Map<String, Object?>>[for (final field in content) field.toJson()],
    if (parameters.isNotEmpty) 'parameters': <Map<String, Object?>>[for (final field in parameters) field.toJson()],
    if (slots.isNotEmpty) 'slots': <Map<String, Object?>>[for (final slot in slots) slot.toJson()],
    if (variants case final value?) 'variants': value.toJson(),
    'tree': tree.toJson(),
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('doc', doc)
    ..value('families', families)
    ..value('content', content)
    ..value('parameters', parameters)
    ..value('slots', slots)
    ..value('variants', variants)
    ..value('tree', tree)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
