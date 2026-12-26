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
import 'package:fiber_app_spec/src/values/variant_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

part 'kinds/data_value_spec.dart';
part 'kinds/extended_value_spec.dart';
part 'kinds/external_value_spec.dart';
part 'kinds/sealed_value_spec.dart';

/// One type a field takes that is not an enum, such as `StrokeSide`, `Fill`, `States` or `Color`.
///
/// The family is closed, and each kind says how a tool builds a value: a [DataValueSpec] from its fields, a
/// [SealedValueSpec] from one of its variants, an [ExtendedValueSpec] from a class of the app, and an
/// [ExternalValueSpec] is a type of Flutter or Dart a tool knows by its [name]:
///
/// ```dart
/// switch (Spec.current.valueNamed('StrokeSide')!) {
///   DataValueSpec(:final fields) => print(fields.length),
///   SealedValueSpec(:final variants) => print(variants.length),
///   ExtendedValueSpec() => print('written by the app'),
///   ExternalValueSpec(:final editor) => print(editor),
/// }
/// ```
sealed class ValueSpec with Parity {
  /// The name of the type, such as `StrokeSide`.
  final String name;

  /// The names of its type parameters, such as `T` for `States<T>`, empty when it has none.
  final List<String> typeParameters;

  /// What the value is, in a sentence.
  final String doc;

  /// The file of fiber_app that declares it, from `lib/`, or empty for an external type.
  final String file;

  /// A value named [name].
  const ValueSpec({required this.name, this.typeParameters = const <String>[], this.doc = '', this.file = ''});

  /// Reads a value from the JSON of a description; a kind this version does not know reads as an external type.
  @internal
  factory ValueSpec.read(JsonReader json) {
    final name = json.string('name');
    final typeParameters = json.strings('typeParameters');
    final doc = json.optionalString('doc') ?? '';
    final file = json.optionalString('file') ?? '';
    if (!json.has('kind')) throw json.missing('kind');
    return switch (json.optionalString('kind')) {
      'data' => DataValueSpec(
        name: name,
        typeParameters: typeParameters,
        doc: doc,
        file: file,
        fields: json.objects(key: 'fields', read: FieldSpec.read),
      ),
      'sealed' => SealedValueSpec(
        name: name,
        typeParameters: typeParameters,
        doc: doc,
        file: file,
        variants: json.objects(key: 'variants', read: VariantSpec.read),
      ),
      'extended' => ExtendedValueSpec(name: name, typeParameters: typeParameters, doc: doc, file: file),
      _ => ExternalValueSpec(
        name: name,
        typeParameters: typeParameters,
        doc: doc,
        file: file,
        editor: json.optionalEnum(key: 'editor', values: ValueEditor.values),
      ),
    };
  }

  /// The kind as the JSON of a description writes it, such as `data`.
  String get kindName;

  /// The keys of the kind, written after those every value has.
  Map<String, Object?> get _kindJson;

  /// The value as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'kind': kindName,
    if (typeParameters.isNotEmpty) 'typeParameters': typeParameters,
    if (doc.isNotEmpty) 'doc': doc,
    if (file.isNotEmpty) 'file': file,
    ..._kindJson,
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'name', value: name)
    ..value(name: 'typeParameters', value: typeParameters)
    ..value(name: 'doc', value: doc)
    ..value(name: 'file', value: file);
}
