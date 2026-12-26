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

/// An image of the app, by the path of its asset, with the images an Apple system shows in dark mode and tinted,
/// written `{"image": {"asset": "images.icon", "dark": "images.iconDark", "tinted": "images.iconTinted"}}`.
final class ImageStandard extends StandardValue {
  /// The path of the asset, such as `images.icon`.
  final String asset;

  /// The asset shown in dark mode, or null to show [asset].
  final String? dark;

  /// The asset an Apple system tints, in shades of grey, or null to derive it from [asset].
  final String? tinted;

  /// The image [asset].
  const ImageStandard({required this.asset, this.dark, this.tinted});

  factory ImageStandard._read(JsonReader json) {
    final image = json.object('image');
    return ImageStandard(
      asset: image.string('asset'),
      dark: image.optionalString('dark'),
      tinted: image.optionalString('tinted'),
    );
  }

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      'Assets.$asset';

  @override
  Object toJson() => <String, Object?>{
    'image': <String, Object?>{
      'asset': asset,
      if (dark case final value?) 'dark': value,
      if (tinted case final value?) 'tinted': value,
    },
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'asset', value: asset)
    ..value(name: 'dark', value: dark)
    ..value(name: 'tinted', value: tinted);
}
