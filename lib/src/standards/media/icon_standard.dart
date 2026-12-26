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

/// An icon of the family of the app, by name, written `{"icon": "add"}`.
///
/// It writes the icon of `FamilyIcons`: a `MobileValue<IconGlyph>` on mobile, a `DesktopValue<IconGlyph>` on desktop
/// and an `IconGlyph` on the web, so the code that draws it reads its `current` glyph on mobile and desktop.
final class IconStandard extends StandardValue {
  /// The name of the icon in `FamilyIcons`, such as `add`.
  final String name;

  /// The icon [name].
  const IconStandard(this.name);

  factory IconStandard._read(JsonReader json) => IconStandard(json.string('icon'));

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      'FamilyIcons.$name';

  @override
  Object toJson() => <String, Object?>{'icon': name};

  @override
  void props(ParityProps props) => props.value(name: 'name', value: name);
}
