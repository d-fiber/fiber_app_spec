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
import 'package:fiber_app_spec/src/values/value_editor.dart';
import 'package:fiber_app_spec/src/values/value_kind.dart';
import 'package:fiber_app_spec/src/values/variant_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One type a field takes that is not an enum, such as `StrokeSide`, `Fill`, `States` or `Color`.
///
/// A [ValueKind.data] value has [fields], a [ValueKind.sealed] one has [variants], and an [ValueKind.external] one
/// is a type of Flutter or Dart a tool knows by its [name]:
///
/// ```dart
/// final side = Spec.current.valueNamed('StrokeSide')!;
/// side.kind; // ValueKind.data
/// side.fieldNamed('width')!.unit; // FieldUnit.logicalPixels
/// ```
final class ValueSpec with Parity {
  /// The name of the type, such as `StrokeSide`.
  final String name;

  /// What kind of type it is.
  final ValueKind kind;

  /// The names of its type parameters, such as `T` for `States<T>`, empty when it has none.
  final List<String> typeParameters;

  /// What the value is, in a sentence.
  final String doc;

  /// The file of fiber_app that declares it, from `lib/`, or empty for an external type.
  final String file;

  /// The fields of a [ValueKind.data] value, in the order of its constructor.
  final List<FieldSpec> fields;

  /// The variants of a [ValueKind.sealed] value.
  final List<VariantSpec> variants;

  /// The editor that changes a value of an `external` type, or null when the description opens its fields.
  final ValueEditor? editor;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The value [name] of [kind].
  const ValueSpec({
    required this.name,
    required this.kind,
    this.typeParameters = const <String>[],
    this.doc = '',
    this.file = '',
    this.fields = const <FieldSpec>[],
    this.variants = const <VariantSpec>[],
    this.renamedFrom = const <String>[],
    this.deprecated,
    this.editor,
  });

  /// Reads a value from the JSON of a description.
  @internal
  factory ValueSpec.read(JsonReader json) => ValueSpec(
    name: json.string('name'),
    kind: json.has('kind')
        ? json.optionalEnum('kind', ValueKind.values) ?? ValueKind.external
        : throw json.missing('kind'),
    typeParameters: json.strings('typeParameters'),
    doc: json.optionalString('doc') ?? '',
    file: json.optionalString('file') ?? '',
    fields: json.objects('fields', FieldSpec.read),
    variants: json.objects('variants', VariantSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
    editor: json.optionalEnum('editor', ValueEditor.values),
  );

  /// The field named [name], or null when the value has none.
  FieldSpec? fieldNamed(String name) => fieldIn(fields, name);

  /// The variant named [name], or null when the value has none.
  VariantSpec? variantNamed(String name) {
    for (final variant in variants) {
      if (variant.name == name) return variant;
    }
    return null;
  }

  /// The value as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'kind': kind.name,
    if (typeParameters.isNotEmpty) 'typeParameters': typeParameters,
    if (doc.isNotEmpty) 'doc': doc,
    if (file.isNotEmpty) 'file': file,
    if (fields.isNotEmpty) 'fields': <Map<String, Object?>>[for (final field in fields) field.toJson()],
    if (variants.isNotEmpty) 'variants': <Map<String, Object?>>[for (final variant in variants) variant.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
    if (editor case final value?) 'editor': value.name,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('kind', kind)
    ..value('typeParameters', typeParameters)
    ..value('doc', doc)
    ..value('file', file)
    ..value('fields', fields)
    ..value('variants', variants)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated)
    ..value('editor', editor);
}
