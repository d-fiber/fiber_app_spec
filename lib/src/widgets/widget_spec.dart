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

import 'package:fiber_parity/fiber_parity.dart';
import 'package:fiber_spec/src/fields/field_spec.dart';
import 'package:fiber_spec/src/format/json_reader.dart';
import 'package:fiber_spec/src/platform_family.dart';
import 'package:fiber_spec/src/widgets/widget_variants_spec.dart';
import 'package:meta/meta.dart';

/// One widget: the widget of fiber_app that draws it, its style, its slots, its other parameters and, for a widget
/// the app generates, where its variants come from.
///
/// Its facets and parts are those of its [style]:
///
/// ```dart
/// final pressable = Spec.current.widgetNamed('Pressable')!;
/// pressable.rawWidget; // 'RawPressable'
/// Spec.current.facetsOf(pressable).map((facet) => facet.name); // sizing, spacing, ...
/// ```
final class WidgetSpec with Parity {
  /// The name of the widget the app uses, such as `Pressable`.
  final String name;

  /// The widget of fiber_app that draws it, such as `RawPressable`; the same as [name] when the app uses it as it is.
  final String rawWidget;

  /// The style the widget takes, the name of a style of the description.
  final String style;

  /// What the widget is for, in a sentence.
  final String doc;

  /// The file of fiber_app that declares [rawWidget], from `lib/`.
  final String file;

  /// The families of devices the widget is written for.
  final List<PlatformFamily> families;

  /// The parameters that take a widget, such as `child` or `leading`.
  final List<FieldSpec> slots;

  /// The other parameters, such as the callbacks and the flags of state.
  final List<FieldSpec> parameters;

  /// Where the variants of a generated widget come from, or null when the app uses [rawWidget] as it is.
  final WidgetVariantsSpec? variants;

  /// The widget [name].
  const WidgetSpec({
    required this.name,
    required this.rawWidget,
    required this.style,
    required this.families,
    this.doc = '',
    this.file = '',
    this.slots = const <FieldSpec>[],
    this.parameters = const <FieldSpec>[],
    this.variants,
  });

  /// Reads a widget from the JSON of a description.
  @internal
  factory WidgetSpec.read(JsonReader json) => WidgetSpec(
    name: json.string('name'),
    rawWidget: json.string('rawWidget'),
    style: json.string('style'),
    families: json.optionalEnums('families', PlatformFamily.values) ?? (throw json.missing('families')),
    doc: json.optionalString('doc') ?? '',
    file: json.optionalString('file') ?? '',
    slots: json.objects('slots', FieldSpec.read),
    parameters: json.objects('parameters', FieldSpec.read),
    variants: switch (json.optionalObject('variants')) {
      final JsonReader variants => WidgetVariantsSpec.read(variants),
      null => null,
    },
  );

  /// Whether the app gets the widget from the build, one constructor per variant.
  bool get isGenerated => variants != null;

  /// The slot or parameter named [name], or null when the widget has none.
  FieldSpec? parameterNamed(String name) => fieldIn(slots, name) ?? fieldIn(parameters, name);

  /// The widget as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'rawWidget': rawWidget,
    'style': style,
    'families': <String>[for (final family in families) family.name],
    if (doc.isNotEmpty) 'doc': doc,
    if (file.isNotEmpty) 'file': file,
    if (slots.isNotEmpty) 'slots': <Map<String, Object?>>[for (final slot in slots) slot.toJson()],
    if (parameters.isNotEmpty)
      'parameters': <Map<String, Object?>>[for (final parameter in parameters) parameter.toJson()],
    if (variants case final value?) 'variants': value.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('rawWidget', rawWidget)
    ..value('style', style)
    ..value('doc', doc)
    ..value('file', file)
    ..value('families', families)
    ..value('slots', slots)
    ..value('parameters', parameters)
    ..value('variants', variants);
}
