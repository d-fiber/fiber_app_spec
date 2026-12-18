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
import 'package:fiber_app_spec/src/widgets/slot_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_kind.dart';
import 'package:fiber_app_spec/src/widgets/widget_variants_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One widget: how the app gets it, its style, its slots, what it shows, how it behaves, the states it takes and its
/// variants.
///
/// Its facets and parts are those of its [style]. An editor shows the [content] first, such as the label, then the
/// [parameters], such as the callbacks, and lets the user try only the [states] the widget takes:
///
/// ```dart
/// final pressable = Spec.current.widgetNamed('Pressable')!;
/// pressable.rawWidget; // 'RawPressable'
/// Spec.current.facetsOf(pressable).map((facet) => facet.name); // sizing, spacing, ...
/// ```
final class WidgetSpec with Parity {
  /// The name of the widget the app uses, such as `Pressable`.
  final String name;

  /// How the app gets the widget.
  final WidgetKind kind;

  /// The widget of fiber_app that draws it, such as `RawPressable`; the same as [name] when the app uses it as it is.
  final String rawWidget;

  /// The style the widget takes, the name of a style of the description, or null when it takes none, such as a gap.
  final String? style;

  /// What the widget is for, in a sentence.
  final String doc;

  /// The file of fiber_app that declares [rawWidget], from `lib/`.
  final String file;

  /// The families of devices the widget is written for.
  final List<PlatformFamily> families;

  /// The places that take other widgets, such as `child` or `leading`.
  final List<SlotSpec> slots;

  /// The parameters that say what the widget shows, such as its label or its value.
  final List<FieldSpec> content;

  /// The other parameters, such as the callbacks and the flags of state.
  final List<FieldSpec> parameters;

  /// The states the widget takes, by name, such as `pressed` or `disabled`; the others never show on it.
  final List<String> states;

  /// Where the variants of the widget come from, or null when it has none.
  final WidgetVariantsSpec? variants;

  /// The names the entry had before, the latest last, such as `FiberSurface`, so that a document written with an
  /// older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The widget [name].
  const WidgetSpec({
    required this.name,
    required this.rawWidget,
    required this.families,
    this.kind = WidgetKind.raw,
    this.style,
    this.doc = '',
    this.file = '',
    this.slots = const <SlotSpec>[],
    this.content = const <FieldSpec>[],
    this.parameters = const <FieldSpec>[],
    this.states = const <String>[],
    this.variants,
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a widget from the JSON of a description; a kind this version does not know reads as raw.
  @internal
  factory WidgetSpec.read(JsonReader json) => WidgetSpec(
    name: json.string('name'),
    kind: json.optionalEnum('kind', WidgetKind.values) ?? WidgetKind.raw,
    rawWidget: json.string('rawWidget'),
    style: json.optionalString('style'),
    families: json.optionalEnums('families', PlatformFamily.values) ?? (throw json.missing('families')),
    doc: json.optionalString('doc') ?? '',
    file: json.optionalString('file') ?? '',
    slots: json.objects('slots', SlotSpec.read),
    content: json.objects('content', FieldSpec.read),
    parameters: json.objects('parameters', FieldSpec.read),
    states: json.strings('states'),
    variants: switch (json.optionalObject('variants')) {
      final JsonReader variants => WidgetVariantsSpec.read(variants),
      null => null,
    },
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// Whether the app gets the widget from the build, one constructor per variant.
  bool get isGenerated => kind == WidgetKind.themed;

  /// The slot named [name], or null when the widget has none.
  SlotSpec? slotNamed(String name) {
    for (final slot in slots) {
      if (slot.name == name) return slot;
    }
    return null;
  }

  /// The parameter of [content] or [parameters] named [name], or null when the widget has none.
  FieldSpec? parameterNamed(String name) => fieldIn(content, name) ?? fieldIn(parameters, name);

  /// The widget as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'kind': kind.name,
    'rawWidget': rawWidget,
    if (style case final value?) 'style': value,
    'families': <String>[for (final family in families) family.name],
    if (doc.isNotEmpty) 'doc': doc,
    if (file.isNotEmpty) 'file': file,
    if (slots.isNotEmpty) 'slots': <Map<String, Object?>>[for (final slot in slots) slot.toJson()],
    if (content.isNotEmpty) 'content': <Map<String, Object?>>[for (final field in content) field.toJson()],
    if (parameters.isNotEmpty)
      'parameters': <Map<String, Object?>>[for (final parameter in parameters) parameter.toJson()],
    if (states.isNotEmpty) 'states': states,
    if (variants case final value?) 'variants': value.toJson(),
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('kind', kind)
    ..value('rawWidget', rawWidget)
    ..value('style', style)
    ..value('doc', doc)
    ..value('file', file)
    ..value('families', families)
    ..value('slots', slots)
    ..value('content', content)
    ..value('parameters', parameters)
    ..value('states', states)
    ..value('variants', variants)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
