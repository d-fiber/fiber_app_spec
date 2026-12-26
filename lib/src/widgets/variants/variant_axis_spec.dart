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

import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One axis along which the variants of a widget change, such as its size or its emphasis.
///
/// The variants of a widget are every combination of the values of its axes; the app picks one value per axis:
///
/// ```dart
/// const VariantAxisSpec(name: 'size', values: <String>['small', 'medium', 'large'], defaultValue: 'medium');
/// // Button.primary(label, size: ButtonSize.small)
/// ```
final class VariantAxisSpec with Parity {
  /// The name of the axis, such as `size`.
  final String name;

  /// What the axis changes, in a sentence.
  final String doc;

  /// Its values, in their order.
  final List<String> values;

  /// The value taken when the app picks none, or null when it must pick one.
  final String? defaultValue;

  /// The axis [name] of [values].
  const VariantAxisSpec({required this.name, required this.values, this.doc = '', this.defaultValue});

  /// Reads an axis from the JSON of a description.
  @internal
  factory VariantAxisSpec.read(JsonReader json) => VariantAxisSpec(
    name: json.string('name'),
    doc: json.optionalString('doc') ?? '',
    values: json.strings('values'),
    defaultValue: json.optionalString('default'),
  );

  /// The axis as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    if (doc.isNotEmpty) 'doc': doc,
    'values': values,
    if (defaultValue case final value?) 'default': value,
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'name', value: name)
    ..value(name: 'doc', value: doc)
    ..value(name: 'values', value: values)
    ..value(name: 'defaultValue', value: defaultValue);
}
