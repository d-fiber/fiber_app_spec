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

part of '../value_spec.dart';

/// A class of fiber_app built by its constructor from its [fields], such as `StrokeSide`.
///
/// ```dart
/// final side = Spec.current.valueNamed('StrokeSide')! as DataValueSpec;
/// side.fieldNamed('width')!.unit; // FieldUnit.logicalPixels
/// ```
final class DataValueSpec extends ValueSpec {
  /// The fields of the value, in the order of its constructor.
  final List<FieldSpec> fields;

  /// The value [name] built from [fields].
  const DataValueSpec({
    required super.name,
    super.typeParameters,
    super.doc,
    super.file,
    this.fields = const <FieldSpec>[],
  });

  /// The field named [name], or null when the value has none.
  FieldSpec? fieldNamed(String name) => fields.where((field) => field.name == name).firstOrNull;

  @override
  String get kindName => 'data';

  @override
  Map<String, Object?> get _kindJson => <String, Object?>{
    if (fields.isNotEmpty) 'fields': fields.map((field) => field.toJson()).toList(),
  };

  @override
  void props(ParityProps props) {
    super.props(props);
    props.value(name: 'fields', value: fields);
  }
}
