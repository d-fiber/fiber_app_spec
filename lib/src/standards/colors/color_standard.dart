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

/// A color for each mode of the theme, each an ARGB number, written
/// `{"color": {"light": "0xFFFA062B", "dark": "0xFF0B0B0C"}}`.
///
/// Like `ThemeColor`, it may give other colors for a medium or a high contrast and for an elevated interface, each
/// with its own light and dark, follow the accent the user picked, and be written in the Display P3 space:
///
/// ```json
/// {"color": {"light": "0xFF007AFF", "dark": "0xFF0A84FF", "highContrast": {"light": "0xFF0040DD", "dark": "0xFF409CFF"}}}
/// ```
final class ColorStandard extends StandardValue {
  /// The color in light mode, such as `0xFFFA062B`.
  final int light;

  /// The color in dark mode.
  final int dark;

  /// The colors for a medium contrast, or null to keep these.
  final ColorStandard? mediumContrast;

  /// The colors for a high contrast, or null to keep these.
  final ColorStandard? highContrast;

  /// The colors for an elevated interface, such as a sheet over the page, or null to keep these.
  final ColorStandard? elevated;

  /// Whether the color follows the accent the user picked on the system, these being used where there is none.
  final bool isDynamicAccent;

  /// Whether the numbers are in the Display P3 space rather than sRGB.
  final bool isDisplayP3;

  /// The color [light] in light mode and [dark] in dark mode.
  const ColorStandard({
    required this.light,
    required this.dark,
    this.mediumContrast,
    this.highContrast,
    this.elevated,
    this.isDynamicAccent = false,
    this.isDisplayP3 = false,
  });

  factory ColorStandard._read(JsonReader json) => ColorStandard._modes(json.object('color'));

  factory ColorStandard._modes(JsonReader json) {
    ColorStandard? mode(String key) => json.has(key) ? ColorStandard._modes(json.object(key)) : null;
    return ColorStandard(
      light: _argb(json: json, key: 'light'),
      dark: _argb(json: json, key: 'dark'),
      mediumContrast: mode('mediumContrast'),
      highContrast: mode('highContrast'),
      elevated: mode('elevated'),
      isDynamicAccent: json.flag('isDynamicAccent'),
      isDisplayP3: json.optionalString('space') == 'displayP3',
    );
  }

  static int _argb({required JsonReader json, required String key}) {
    final text = json.string(key);
    final value = RegExp(r'^0x[0-9A-F]{8}$').hasMatch(text) ? int.parse(text.substring(2), radix: 16) : null;
    return value ??
        (throw SpecFormatException(
          code: SpecErrorCode.wrongType,
          path: json.pathOf(key),
          message: 'expected an ARGB color, such as "0xFFFA062B".',
        ));
  }

  static String _hex(int value) => '0x${value.toRadixString(16).toUpperCase().padLeft(8, '0')}';

  String _color(int value) {
    if (!isDisplayP3) return 'Color(${_hex(value)})';
    String channel(int shift) => StandardValue._number(((value >> shift) & 0xFF) / 255);
    return 'Color.from(alpha: ${channel(24)}, red: ${channel(16)}, green: ${channel(8)}, blue: ${channel(0)}, '
        'colorSpace: ColorSpace.displayP3)';
  }

  String _themeColor() {
    final arguments = <String>[
      'light: ${_color(light)}',
      'dark: ${_color(dark)}',
      if (mediumContrast case final value?) 'mediumContrast: ${value._themeColor()}',
      if (highContrast case final value?) 'highContrast: ${value._themeColor()}',
      if (elevated case final value?) 'elevated: ${value._themeColor()}',
    ];
    return '${isDynamicAccent ? 'ThemeColor.dynamicAccent' : 'ThemeColor'}(${arguments.join(', ')})';
  }

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      'const ${_themeColor()}.color';

  @override
  Object toJson() => <String, Object?>{'color': _toJson()};

  Map<String, Object?> _toJson() => <String, Object?>{
    'light': _hex(light),
    'dark': _hex(dark),
    if (mediumContrast case final value?) 'mediumContrast': value._toJson(),
    if (highContrast case final value?) 'highContrast': value._toJson(),
    if (elevated case final value?) 'elevated': value._toJson(),
    if (isDynamicAccent) 'isDynamicAccent': true,
    if (isDisplayP3) 'space': 'displayP3',
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'light', value: light)
    ..value(name: 'dark', value: dark)
    ..value(name: 'mediumContrast', value: mediumContrast)
    ..value(name: 'highContrast', value: highContrast)
    ..value(name: 'elevated', value: elevated)
    ..value(name: 'isDynamicAccent', value: isDynamicAccent)
    ..value(name: 'isDisplayP3', value: isDisplayP3);
}
