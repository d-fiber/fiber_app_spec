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
import 'package:fiber_app_spec/src/widgets/variants/variant_axis_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

part 'sources/catalogue_variants_spec.dart';
part 'sources/icon_variants_spec.dart';
part 'sources/token_variants_spec.dart';

/// Where the constructors of a generated widget come from, and the axes they change along.
///
/// The family is closed: [CatalogueVariantsSpec] takes the variants of the widget catalogue, such as
/// `Button.primary`; [TokenVariantsSpec] gives one constructor per token of a part of the theme, and
/// [IconVariantsSpec] one per icon of the family. The variant named [unnamed] gives the constructor without a name:
///
/// ```dart
/// const CatalogueVariantsSpec(unnamed: 'pressable'); // Pressable(...)
/// const TokenVariantsSpec(tokens: 'fonts', parameter: 'style'); // Text.body1(...)
/// ```
sealed class WidgetVariantsSpec with Parity {
  /// The variant that gives the constructor without a name, or null when every variant is named.
  final String? unnamed;

  /// The axes the variants change along, such as the size, in their order.
  final List<VariantAxisSpec> axes;

  /// Variants with an [unnamed] one and [axes].
  const WidgetVariantsSpec({this.unnamed, this.axes = const <VariantAxisSpec>[]});

  /// Reads the variants from the JSON of a description; without a `source`, they come from the catalogue.
  @internal
  factory WidgetVariantsSpec.read(JsonReader json) {
    final unnamed = json.optionalString('unnamed');
    final axes = json.objects(key: 'axes', read: VariantAxisSpec.read);
    return switch (json.optionalString('source')) {
      'tokens' => TokenVariantsSpec(
        tokens: json.string('tokens'),
        parameter: json.string('parameter'),
        unnamed: unnamed,
        axes: axes,
      ),
      'icons' => IconVariantsSpec(parameter: json.string('parameter'), unnamed: unnamed, axes: axes),
      _ => CatalogueVariantsSpec(unnamed: unnamed, axes: axes),
    };
  }

  /// The source as the JSON of a description writes it, such as `tokens`.
  String get sourceName;

  /// The keys of the source, written after `source`.
  Map<String, Object?> get _sourceJson;

  /// The constructor a variant named [name] gives: empty for the [unnamed] one, else [name].
  String constructorOf(String name) => name == unnamed ? '' : name;

  /// The variants as the JSON of a description writes them.
  Map<String, Object?> toJson() => <String, Object?>{
    'source': sourceName,
    ..._sourceJson,
    if (unnamed case final value?) 'unnamed': value,
    if (axes.isNotEmpty) 'axes': axes.map((axis) => axis.toJson()).toList(),
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'unnamed', value: unnamed)
    ..value(name: 'axes', value: axes);
}
