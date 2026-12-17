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
import 'package:fiber_spec/src/format/json_reader.dart';
import 'package:meta/meta.dart';

/// Where the variants of a generated widget come from: one constructor for each getter of a part of the theme.
///
/// The getter named [unnamed] gives the constructor without a name, every other getter a named one, except those
/// [excluded], which belong to another widget of the same part:
///
/// ```dart
/// // Surfaces has the getters pressable, bounceable and card.
/// const WidgetVariantsSpec(themePart: 'surfaces', unnamed: 'pressable', excluded: ['bounceable']);
/// // Pressable(...) and Pressable.card(...).
/// ```
final class WidgetVariantsSpec with Parity {
  /// The part of the theme whose getters are the variants, such as `surfaces`.
  final String themePart;

  /// The getter that gives the constructor without a name, or null when every variant is named.
  final String? unnamed;

  /// The getters that are not variants of this widget.
  final List<String> excluded;

  /// The variants read from [themePart].
  const WidgetVariantsSpec({required this.themePart, this.unnamed, this.excluded = const <String>[]});

  /// Reads the variants from the JSON of a description.
  @internal
  factory WidgetVariantsSpec.read(JsonReader json) => WidgetVariantsSpec(
    themePart: json.string('themePart'),
    unnamed: json.optionalString('unnamed'),
    excluded: json.strings('excluded'),
  );

  /// The constructor a getter of the part gives, empty for the unnamed one, or null when it gives none.
  String? constructorOf(String getter) {
    if (excluded.contains(getter)) return null;
    return getter == unnamed ? '' : getter;
  }

  /// The variants as the JSON of a description writes them.
  Map<String, Object?> toJson() => <String, Object?>{
    'themePart': themePart,
    if (unnamed case final value?) 'unnamed': value,
    if (excluded.isNotEmpty) 'excluded': excluded,
  };

  @override
  void props(ParityProps props) => props
    ..value('themePart', themePart)
    ..value('unnamed', unnamed)
    ..value('excluded', excluded);
}
