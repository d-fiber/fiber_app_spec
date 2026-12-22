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
import 'package:fiber_app_spec/src/catalogue/catalogue_values.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One look of a widget in the file of a family, such as the `primary` button of `mobile.json`.
///
/// Its values sit beside its `doc` and its `extends`: `all` for every platform of the family, and a key per platform
/// for what that platform changes on top of them:
///
/// ```json
/// "secondary": {
///   "doc": "The button of a second action.",
///   "extends": "primary",
///   "all": {"object": {"type": "ButtonStyle", "fields": {"background": ...}}},
///   "ios": {"object": {"type": "ButtonStyle", "fields": {"shape": ...}}}
/// }
/// ```
final class FamilyVariant with Parity {
  /// What the variant is for, written as the doc of its constructor.
  final String doc;

  /// The variant this one starts from, or null when it starts from nothing.
  final String? extendsVariant;

  /// The values of the variant, for every platform of the family and for each one.
  final CatalogueValues values;

  /// A variant with [values].
  const FamilyVariant({this.doc = '', this.extendsVariant, this.values = const CatalogueValues()});

  /// Reads a variant from the JSON of the file of a family.
  @internal
  factory FamilyVariant.read(JsonReader json) => FamilyVariant(
    doc: json.optionalString('doc') ?? '',
    extendsVariant: json.optionalString('extends'),
    values: CatalogueValues.read(json, skipped: const <String>['doc', 'extends']),
  );

  /// The variant as the JSON of the file of a family writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    if (doc.isNotEmpty) 'doc': doc,
    if (extendsVariant case final value?) 'extends': value,
    ...values.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value('doc', doc)
    ..value('extendsVariant', extendsVariant)
    ..value('values', values);
}
