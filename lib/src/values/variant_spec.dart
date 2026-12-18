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
import 'package:fiber_app_spec/src/fields/rendering_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One variant of a sealed value, such as `ColorFill`, the variant of `Fill` built by `Fill.color`.
///
/// ```dart
/// final color = Spec.current.valueNamed('Fill')!.variantNamed('ColorFill')!;
/// color.constructor; // 'color'
/// color.fields.single.isPositional; // true
/// ```
final class VariantSpec with Parity {
  /// The class of the variant, such as `ColorFill`.
  final String name;

  /// The name of the constructor of the sealed class that builds it, such as `color` for `Fill.color`, or null when
  /// the variant is built by its own class.
  final String? constructor;

  /// What the variant is, in a sentence.
  final String doc;

  /// The fields of the variant, in the order of its constructor.
  final List<FieldSpec> fields;

  /// How fiber_app draws the variant, or null when it draws it.
  final RenderingSpec? rendering;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The variant [name].
  const VariantSpec({
    required this.name,
    required this.fields,
    this.constructor,
    this.doc = '',
    this.renamedFrom = const <String>[],
    this.deprecated,
    this.rendering,
  });

  /// Reads a variant from the JSON of a description.
  @internal
  factory VariantSpec.read(JsonReader json) => VariantSpec(
    name: json.string('name'),
    constructor: json.optionalString('constructor'),
    doc: json.optionalString('doc') ?? '',
    fields: json.objects('fields', FieldSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
    rendering: switch (json.optionalObject('rendering')) {
      final JsonReader rendering => RenderingSpec.read(rendering),
      null => null,
    },
  );

  /// The field named [name], or null when the variant has none.
  FieldSpec? fieldNamed(String name) => fieldIn(fields, name);

  /// The variant as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    if (constructor case final value?) 'constructor': value,
    if (doc.isNotEmpty) 'doc': doc,
    'fields': <Map<String, Object?>>[for (final field in fields) field.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
    if (rendering case final value?) 'rendering': value.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('constructor', constructor)
    ..value('doc', doc)
    ..value('fields', fields)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated)
    ..value('rendering', rendering);
}
