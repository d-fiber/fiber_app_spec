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

/// A token of the theme, such as `interaction.pressed`, at an [alpha] when one is given, written
/// `{"token": "colors.action.primary", "alpha": {"token": "opacities.highlight"}}`.
final class TokenStandard extends StandardValue {
  /// The path of the token: its part, its group when it has one, and its name.
  final String path;

  /// The opacity the color of the token is drawn at, a number or another token, or null to keep its own.
  final StandardValue? alpha;

  /// The token at [path].
  const TokenStandard({required this.path, this.alpha});

  factory TokenStandard._read(JsonReader json) => TokenStandard(
    path: json.string('token'),
    alpha: json.has('alpha') ? StandardValue.read(json: json.raw('alpha'), path: json.pathOf('alpha')) : null,
  );

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final className = tokens(path) ?? (throw ArgumentError.value(path, 'path', 'is not a known token'));
    final token = isThemeStatic ? 'Theme.$path' : 'const $className().${path.substring(path.lastIndexOf('.') + 1)}';
    return switch (alpha) {
      final alpha? => '$token.withValues(alpha: ${alpha.dartSource(tokens: tokens, isThemeStatic: isThemeStatic)})',
      null => token,
    };
  }

  @override
  Object toJson() => <String, Object?>{'token': path, if (alpha case final alpha?) 'alpha': alpha.toJson()};

  @override
  List<StandardValue> get children => <StandardValue>[?alpha];

  @override
  List<String> get tokens => <String>[path, ...super.tokens];

  @override
  void props(ParityProps props) => props
    ..value(name: 'path', value: path)
    ..value(name: 'alpha', value: alpha);
}
