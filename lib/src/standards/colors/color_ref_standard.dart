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

/// A color of a setting of the app, written `{"colorRef": {"token": "colors.background.primary"}}` to follow a token
/// of the theme, or `{"colorRef": {"color": {"light": "0xFFFFFFFF", "dark": "0xFF000000"}}}` for its own color.
///
/// A native file takes the color of each mode from it, such as the background of the launch screen in light and in
/// dark mode, so that it changes with the theme.
final class ColorRefStandard extends StandardValue {
  /// The path of the token it follows, or null when it has its own [ownColor].
  final String? tokenPath;

  /// Its own color, or null when it follows the token at [tokenPath].
  final ColorStandard? ownColor;

  /// The color of the token at [path].
  const ColorRefStandard.token(String path) : tokenPath = path, ownColor = null;

  /// Its own [color].
  const ColorRefStandard.color(ColorStandard color) : tokenPath = null, ownColor = color;

  factory ColorRefStandard._read(JsonReader json) {
    final ref = json.object('colorRef');
    if (ref.has('token')) return ColorRefStandard.token(ref.string('token'));
    return ColorRefStandard.color(ColorStandard._modes(ref.object('color')));
  }

  /// The token or the color, as a value of its own.
  StandardValue get color => ownColor ?? TokenStandard(path: tokenPath!);

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      color.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInConstant);

  @override
  Object toJson() => <String, Object?>{
    'colorRef': <String, Object?>{
      if (tokenPath case final path?) 'token': path,
      if (ownColor case final value?) 'color': value._toJson(),
    },
  };

  @override
  List<StandardValue> get children => <StandardValue>[color];

  @override
  void props(ParityProps props) => props
    ..value(name: 'tokenPath', value: tokenPath)
    ..value(name: 'ownColor', value: ownColor);
}
