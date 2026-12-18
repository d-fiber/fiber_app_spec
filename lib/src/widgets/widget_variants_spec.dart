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
import 'package:fiber_app_spec/src/widgets/variant_axis_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// Where the variants of a widget come from: the getters of a part of the theme, the axes they change along, or both.
///
/// With [themePart], each getter gives a constructor: the getter named [unnamed] the one without a name, every other
/// a named one, except those [excluded], which belong to another widget of the same part. [axes] add parameters that
/// pick a value along each axis:
///
/// ```dart
/// // Surfaces has the getters pressable, bounceable and card.
/// const WidgetVariantsSpec(themePart: 'surfaces', unnamed: 'pressable', excluded: ['bounceable']);
/// // Pressable(...) and Pressable.card(...).
/// ```
final class WidgetVariantsSpec with Parity {
  /// The part of the theme whose getters are the variants, such as `surfaces`, or null when they come from [axes].
  final String? themePart;

  /// The getter that gives the constructor without a name, or null when every variant is named.
  final String? unnamed;

  /// The getters that are not variants of this widget.
  final List<String> excluded;

  /// The axes the variants change along, such as the size, in their order.
  final List<VariantAxisSpec> axes;

  /// The variants read from [themePart] and [axes].
  const WidgetVariantsSpec({
    this.themePart,
    this.unnamed,
    this.excluded = const <String>[],
    this.axes = const <VariantAxisSpec>[],
  });

  /// Reads the variants from the JSON of a description.
  @internal
  factory WidgetVariantsSpec.read(JsonReader json) => WidgetVariantsSpec(
    themePart: json.optionalString('themePart'),
    unnamed: json.optionalString('unnamed'),
    excluded: json.strings('excluded'),
    axes: json.objects('axes', VariantAxisSpec.read),
  );

  /// The constructor a getter of the part gives, empty for the unnamed one, or null when it gives none.
  String? constructorOf(String getter) {
    if (themePart == null || excluded.contains(getter)) return null;
    return getter == unnamed ? '' : getter;
  }

  /// The variants as the JSON of a description writes them.
  Map<String, Object?> toJson() => <String, Object?>{
    if (themePart case final value?) 'themePart': value,
    if (unnamed case final value?) 'unnamed': value,
    if (excluded.isNotEmpty) 'excluded': excluded,
    if (axes.isNotEmpty) 'axes': <Map<String, Object?>>[for (final axis in axes) axis.toJson()],
  };

  @override
  void props(ParityProps props) => props
    ..value('themePart', themePart)
    ..value('unnamed', unnamed)
    ..value('excluded', excluded)
    ..value('axes', axes);
}
