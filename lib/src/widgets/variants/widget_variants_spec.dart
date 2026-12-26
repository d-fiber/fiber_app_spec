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
import 'package:fiber_app_spec/src/widgets/variants/variant_source.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// Where the constructors of a generated widget come from: the widget catalogue, the tokens of a part of the theme or
/// the icons of the family, and the axes they change along.
///
/// The catalogue gives the variants of a styled widget, such as `Button.primary`; the tokens give one constructor
/// each, which sets the raw widget's [parameter] to the token; the icons do the same with each icon of the family.
/// The variant named [unnamed] gives the constructor without a name:
///
/// ```dart
/// const WidgetVariantsSpec(source: VariantSource.catalogue, unnamed: 'pressable'); // Pressable(...)
/// const WidgetVariantsSpec(source: VariantSource.tokens, tokens: 'fonts', parameter: 'style'); // Text.body1(...)
/// ```
final class WidgetVariantsSpec with Parity {
  /// Where the constructors come from.
  final VariantSource source;

  /// The part or the group of the theme whose tokens are the variants, such as `fonts` or `spacing`, when [source] is
  /// [VariantSource.tokens].
  final String? tokens;

  /// The parameter of the raw widget each variant sets, such as `style` for `RawText` or `icon` for `RawIcon`, when
  /// [source] is [VariantSource.tokens] or [VariantSource.icons].
  final String? parameter;

  /// The variant that gives the constructor without a name, or null when every variant is named.
  final String? unnamed;

  /// The axes the variants change along, such as the size, in their order.
  final List<VariantAxisSpec> axes;

  /// The variants from [source].
  const WidgetVariantsSpec({
    this.source = VariantSource.catalogue,
    this.tokens,
    this.parameter,
    this.unnamed,
    this.axes = const <VariantAxisSpec>[],
  });

  /// Reads the variants from the JSON of a description; without a source, they come from the catalogue.
  @internal
  factory WidgetVariantsSpec.read(JsonReader json) => WidgetVariantsSpec(
    source: json.optionalEnum('source', VariantSource.values) ?? VariantSource.catalogue,
    tokens: json.optionalString('tokens'),
    parameter: json.optionalString('parameter'),
    unnamed: json.optionalString('unnamed'),
    axes: json.objects('axes', VariantAxisSpec.read),
  );

  /// The constructor a variant named [name] gives: empty for the [unnamed] one, else [name].
  String constructorOf(String name) => name == unnamed ? '' : name;

  /// The variants as the JSON of a description writes them.
  Map<String, Object?> toJson() => <String, Object?>{
    'source': source.name,
    if (tokens case final value?) 'tokens': value,
    if (parameter case final value?) 'parameter': value,
    if (unnamed case final value?) 'unnamed': value,
    if (axes.isNotEmpty) 'axes': <Map<String, Object?>>[for (final axis in axes) axis.toJson()],
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'source', value: source)
    ..value(name: 'tokens', value: tokens)
    ..value(name: 'parameter', value: parameter)
    ..value(name: 'unnamed', value: unnamed)
    ..value(name: 'axes', value: axes);
}
