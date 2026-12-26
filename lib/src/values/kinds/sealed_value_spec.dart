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

/// A sealed family of fiber_app whose value is one of its [variants], such as `Fill` and `Fill.color`.
///
/// ```dart
/// final fill = Spec.current.valueNamed('Fill')! as SealedValueSpec;
/// fill.variantNamed('ColorFill')!.constructor; // 'color'
/// ```
final class SealedValueSpec extends ValueSpec {
  /// The variants of the family.
  final List<VariantSpec> variants;

  /// The family [name] of [variants].
  const SealedValueSpec({
    required super.name,
    super.typeParameters,
    super.doc,
    super.file,
    this.variants = const <VariantSpec>[],
  });

  /// The variant named [name], or null when the family has none.
  VariantSpec? variantNamed(String name) => variants.where((variant) => variant.name == name).firstOrNull;

  @override
  String get kindName => 'sealed';

  @override
  Map<String, Object?> get _kindJson => <String, Object?>{
    if (variants.isNotEmpty) 'variants': variants.map((variant) => variant.toJson()).toList(),
  };

  @override
  void props(ParityProps props) {
    super.props(props);
    props.value(name: 'variants', value: variants);
  }
}
