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

part of '../standard_value.dart';

/// The shadows of an elevation, drawn in their order, written
/// `{"shadows": [{"color": {"token": "colors.shadow.primary"}, "y": 2, "blur": 6}]}`.
final class ShadowsStandard extends StandardValue {
  /// The shadows.
  final List<ShadowStandard> shadows;

  /// The elevation made of [shadows].
  const ShadowsStandard(this.shadows);

  factory ShadowsStandard._read(JsonReader json) => ShadowsStandard(json.objects('shadows', ShadowStandard._read));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '<BoxShadow>[${shadows.map((shadow) => 'BoxShadow(${shadow._dartSource(tokens, isThemeStatic: isThemeStatic)})').join(', ')}]';

  @override
  Object toJson() => <String, Object?>{
    'shadows': <Map<String, Object?>>[for (final shadow in shadows) shadow._toJson()],
  };

  @override
  List<StandardValue> get children => <StandardValue>[for (final shadow in shadows) shadow.color];

  @override
  void props(ParityProps props) => props.value(name: 'shadows', value: shadows);
}
