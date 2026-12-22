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

import 'dart:convert';

import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/format/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/spec_format_exception.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_maps.dart';
import 'package:fiber_app_spec/src/standards/token_resolver.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// A value a new app starts with, such as the 8 of the `small` spacing in the catalogue of mobile.
///
/// The widget catalogue writes its values as standard values. `fiber create` writes one with [dartSource], and Fiber
/// Forge shows it as the starting point of an editor. A value that names a token of the theme, such as
/// `colors.shadow.primary`, is written through the class that holds it:
///
/// ```dart
/// final mobile = FamilyCatalogue.parse(mobileText);
/// final ios = mobile.resolvedFor(HostPlatform.ios);
/// ios.theme['spacing']!['small']!.dartSource(tokens: Spec.current.tokenClassOf); // '8'
/// ```
sealed class StandardValue with Parity {
  /// A value of a subclass.
  const StandardValue();

  /// Reads the value [json], found at [path] of a description.
  @internal
  factory StandardValue.read(Object? json, {required String path}) {
    switch (json) {
      case final bool value:
        return BoolStandard(value);
      case final num value:
        return NumberStandard(value);
      case final Map<String, Object?> map:
        final reader = JsonReader.at(map, path: path);
        for (final MapEntry(:key, value: read) in _readers.entries) {
          if (reader.has(key)) return read(reader);
        }
        if (PlatformMapStandard._isPlatformMap(map)) return PlatformMapStandard._read(reader);
        if (map.isNotEmpty) return UnknownStandard(map);
    }
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: path,
      message: 'expected a number, true or false, or an object with one of ${_readers.keys.join(', ')}.',
    );
  }

  static final Map<String, StandardValue Function(JsonReader json)> _readers =
      <String, StandardValue Function(JsonReader json)>{
        'enum': EnumStandard._read,
        'color': ColorStandard._read,
        'brand': BrandStandard._read,
        'token': TokenStandard._read,
        'milliseconds': DurationStandard._read,
        'cubic': CubicStandard._read,
        'font': FontStandard._read,
        'shadows': ShadowsStandard._read,
        'insets': InsetsStandard._read,
        'gradient': GradientStandard._read,
        'asset': AssetStandard._read,
        'icon': IconStandard._read,
        'string': StringStandard._read,
        'bind': BindStandard._read,
        'action': ActionStandard._read,
        'instance': InstanceStandard._read,
        'responsive': ResponsiveStandard._read,
        'colorRef': ColorRefStandard._read,
        'image': ImageStandard._read,
        'vector': VectorStandard._read,
        'localized': LocalizedStandard._read,
        'perPlatform': PerPlatformStandard._read,
        'size': SizeStandard._read,
        'point': PointStandard._read,
        'enumSet': EnumSetStandard._read,
        'file': FileStandard._read,
        'object': ObjectStandard._read,
        'list': ListStandard._read,
        'code': CodeStandard._read,
      };

  /// Whether the value is a constant of Dart, so that `const` can be written before it.
  bool get isConstant;

  /// The value as Dart writes it, the tokens it names written through [tokens].
  ///
  /// Inside a constant, where `const` is already written, set [isInConstant] so that it is not written again. Set
  /// [isThemeStatic] to read each token through the parts `Theme` holds, as a generated widget does:
  ///
  /// ```dart
  /// const TokenStandard('spacing.small').dartSource(tokens: Spec.current.tokenClassOf); // 'const Spacing().small'
  /// const TokenStandard('spacing.small').dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true); // 'Theme.spacing.small'
  /// ```
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false});

  /// The value as the JSON of a description writes it.
  Object toJson();

  /// The tokens of the theme the value names, such as `interaction.pressed`, in the order they come.
  List<String> get tokens => <String>[for (final child in children) ...child.tokens];

  /// The objects the value builds, itself included, in the order they come.
  List<ObjectStandard> get objects => <ObjectStandard>[for (final child in children) ...child.objects];

  /// The values the value holds, such as the fields of an object or the items of a list, in the order they come.
  List<StandardValue> get children => const <StandardValue>[];

  /// The value [platform] takes: each [PlatformMapStandard] replaced by its value for [platform], the objects and the
  /// lists rebuilt around them, and every other value kept as it is.
  ///
  /// The catalogue of a family writes each value once per platform; this gives the plain value of one of them:
  ///
  /// ```dart
  /// const PlatformMapStandard(<String, StandardValue>{'android': NumberStandard(0.96), 'ios': NumberStandard(0.98)})
  ///     .resolvedFor(HostPlatform.ios); // NumberStandard(0.98)
  /// ```
  ///
  /// Throws a [StateError] when a platform map gives no value for [platform]: `FamilyCatalogue.problemsAgainst` finds
  /// it first.
  StandardValue resolvedFor(HostPlatform platform) => switch (this) {
    final PlatformMapStandard map =>
      map.valueOn(platform) ??
          (throw StateError('The value ${jsonEncode(map.toJson())} gives nothing for ${platform.name}.')),
    final value => value,
  };

  /// The value written for [family]: each value that is not an object, a list or already a platform map put in a
  /// [PlatformMapStandard] that gives it to every platform of [HostPlatform.keysOf] the family; on the web, the value
  /// as it is.
  ///
  /// A value already written per platform is kept, so that writing a value twice changes nothing:
  ///
  /// ```dart
  /// const NumberStandard(0.96).wrappedFor(PlatformFamily.mobile); // {"android": 0.96, "ios": 0.96}
  /// ```
  StandardValue wrappedFor(PlatformFamily family) => switch (this) {
    final PlatformMapStandard map => map,
    final value when HostPlatform.keysOf(family).isEmpty => value,
    final value => PlatformMapStandard(<String, StandardValue>{
      for (final platform in HostPlatform.keysOf(family)) platform.name: value,
    }),
  };

  static String _const(StandardValue value, {required bool isInConstant}) =>
      value.isConstant && !isInConstant ? 'const ' : '';

  static List<StandardValue> _list(JsonReader json, String key) {
    final items = json.raw(key);
    if (items is! List<Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAList, path: json.pathOf(key), message: 'expected a list.');
    }
    return <StandardValue>[
      for (var index = 0; index < items.length; index++)
        StandardValue.read(items[index], path: '${json.pathOf(key)}[$index]'),
    ];
  }

  static Map<String, StandardValue> _map(JsonReader? json) => <String, StandardValue>{
    if (json != null)
      for (final key in json.keys) key: StandardValue.read(json.raw(key), path: json.pathOf(key)),
  };

  static Map<String, Object?> _mapJson(Map<String, StandardValue> values) => <String, Object?>{
    for (final MapEntry(:key, :value) in values.entries) key: value.toJson(),
  };

  static String _number(num value) => value is double && value == value.roundToDouble() && value.abs() < 1e15
      ? value.toInt().toString()
      : value.toString();
}

/// A number, such as `16`.
final class NumberStandard extends StandardValue {
  /// The number.
  final num value;

  /// The number [value].
  const NumberStandard(this.value);

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      StandardValue._number(value);

  @override
  Object toJson() => value;

  @override
  void props(ParityProps props) => props.value('value', value);
}

/// `true` or `false`.
final class BoolStandard extends StandardValue {
  /// The flag.
  final bool value;

  /// The flag [value].
  const BoolStandard(this.value);

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) => '$value';

  @override
  Object toJson() => value;

  @override
  void props(ParityProps props) => props.value('value', value);
}

/// A value of an enum, such as `FontFamily.inter`, written `{"enum": "FontFamily.inter"}`.
final class EnumStandard extends StandardValue {
  /// The enum, such as `FontFamily`.
  final String type;

  /// The name of the value, such as `inter`.
  final String value;

  /// The value [value] of [type].
  const EnumStandard({required this.type, required this.value});

  factory EnumStandard._read(JsonReader json) {
    final text = json.string('enum');
    final dot = text.indexOf('.');
    if (dot <= 0 || dot == text.length - 1) {
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: json.pathOf('enum'),
        message: 'expected an enum and its value, such as "FontFamily.inter".',
      );
    }
    return EnumStandard(type: text.substring(0, dot), value: text.substring(dot + 1));
  }

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '$type.$value';

  @override
  Object toJson() => <String, Object?>{'enum': '$type.$value'};

  @override
  void props(ParityProps props) => props
    ..value('type', type)
    ..value('value', value);
}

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
      light: _argb(json, 'light'),
      dark: _argb(json, 'dark'),
      mediumContrast: mode('mediumContrast'),
      highContrast: mode('highContrast'),
      elevated: mode('elevated'),
      isDynamicAccent: json.flag('isDynamicAccent'),
      isDisplayP3: json.optionalString('space') == 'displayP3',
    );
  }

  static int _argb(JsonReader json, String key) {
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
    ..value('light', light)
    ..value('dark', dark)
    ..value('mediumContrast', mediumContrast)
    ..value('highContrast', highContrast)
    ..value('elevated', elevated)
    ..value('isDynamicAccent', isDynamicAccent)
    ..value('isDisplayP3', isDisplayP3);
}

/// The brand color of the app at an [opacity], such as the color laid over a pressed surface, written
/// `{"brand": 0.16}`.
final class BrandStandard extends StandardValue {
  /// The opacity, from 0 to 1.
  final num opacity;

  /// The brand color at [opacity].
  const BrandStandard(this.opacity);

  factory BrandStandard._read(JsonReader json) =>
      BrandStandard(json.optionalNumber('brand') ?? (throw json.missing('brand')));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      'brandAt(${StandardValue._number(opacity)})';

  @override
  Object toJson() => <String, Object?>{'brand': opacity};

  @override
  void props(ParityProps props) => props.value('opacity', opacity);
}

/// A token of the theme, such as `interaction.pressed`, at an [alpha] when one is given, written
/// `{"token": "colors.action.primary", "alpha": {"token": "opacities.highlight"}}`.
final class TokenStandard extends StandardValue {
  /// The path of the token: its part, its group when it has one, and its name.
  final String path;

  /// The opacity the color of the token is drawn at, a number or another token, or null to keep its own.
  final StandardValue? alpha;

  /// The token at [path].
  const TokenStandard(this.path, {this.alpha});

  factory TokenStandard._read(JsonReader json) => TokenStandard(
    json.string('token'),
    alpha: json.has('alpha') ? StandardValue.read(json.raw('alpha'), path: json.pathOf('alpha')) : null,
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
    ..value('path', path)
    ..value('alpha', alpha);
}

/// A duration, written `{"milliseconds": 300}`.
final class DurationStandard extends StandardValue {
  /// The duration in milliseconds.
  final int milliseconds;

  /// A duration of [milliseconds].
  const DurationStandard(this.milliseconds);

  factory DurationStandard._read(JsonReader json) => DurationStandard(json.integer('milliseconds'));

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(this, isInConstant: isInConstant)}Duration(milliseconds: $milliseconds)';

  @override
  Object toJson() => <String, Object?>{'milliseconds': milliseconds};

  @override
  void props(ParityProps props) => props.value('milliseconds', milliseconds);
}

/// A cubic easing curve through its two control points, written `{"cubic": [0.2, 0, 0, 1]}`.
final class CubicStandard extends StandardValue {
  /// The horizontal position of the first control point.
  final num x1;

  /// The vertical position of the first control point.
  final num y1;

  /// The horizontal position of the second control point.
  final num x2;

  /// The vertical position of the second control point.
  final num y2;

  /// The curve through ([x1], [y1]) and ([x2], [y2]).
  const CubicStandard({required this.x1, required this.y1, required this.x2, required this.y2});

  factory CubicStandard._read(JsonReader json) {
    final points = json.raw('cubic');
    if (points is List<Object?> && points.length == 4 && points.every((point) => point is num)) {
      return CubicStandard(x1: points[0]! as num, y1: points[1]! as num, x2: points[2]! as num, y2: points[3]! as num);
    }
    throw SpecFormatException(
      code: SpecErrorCode.wrongType,
      path: json.pathOf('cubic'),
      message: 'expected the four numbers of the control points.',
    );
  }

  List<num> get _points => <num>[x1, y1, x2, y2];

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(this, isInConstant: isInConstant)}Cubic(${_points.map(StandardValue._number).join(', ')})';

  @override
  Object toJson() => <String, Object?>{'cubic': _points};

  @override
  void props(ParityProps props) => props.value('points', _points);
}

/// A style of text, written `{"font": {"size": 16, "weight": 400, "lineHeight": 24, "letterSpacing": 0}}`.
final class FontStandard extends StandardValue {
  /// The size of the letters.
  final num size;

  /// The weight of the letters, from 100 to 900.
  final int weight;

  /// The height of a line, in the unit of [size].
  final num lineHeight;

  /// The space added between letters.
  final num letterSpacing;

  /// A style of text of [size] and [weight].
  const FontStandard({required this.size, required this.weight, required this.lineHeight, required this.letterSpacing});

  factory FontStandard._read(JsonReader json) {
    final font = json.object('font');
    return FontStandard(
      size: font.optionalNumber('size') ?? (throw font.missing('size')),
      weight: font.integer('weight'),
      lineHeight: font.optionalNumber('lineHeight') ?? (throw font.missing('lineHeight')),
      letterSpacing: font.optionalNumber('letterSpacing') ?? 0,
    );
  }

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    const number = StandardValue._number;
    final font =
        'size: ${number(size)}, weight: FontWeight.w$weight, height: ${number(lineHeight)} / ${number(size)}, '
        'letterSpacing: ${number(letterSpacing)}';
    return 'const ThemeFont.all(Font($font)).style';
  }

  @override
  Object toJson() => <String, Object?>{
    'font': <String, Object?>{'size': size, 'weight': weight, 'lineHeight': lineHeight, 'letterSpacing': letterSpacing},
  };

  @override
  void props(ParityProps props) => props
    ..value('size', size)
    ..value('weight', weight)
    ..value('lineHeight', lineHeight)
    ..value('letterSpacing', letterSpacing);
}

/// One shadow of a [ShadowsStandard].
final class ShadowStandard with Parity {
  /// The color of the shadow, a token or a color.
  final StandardValue color;

  /// How far the shadow goes to the right.
  final num x;

  /// How far the shadow goes down.
  final num y;

  /// How much the shadow is blurred.
  final num blur;

  /// How much the shadow grows before it is blurred.
  final num spread;

  /// A shadow of [color], moved by [x] and [y].
  const ShadowStandard({required this.color, this.x = 0, this.y = 0, this.blur = 0, this.spread = 0});

  factory ShadowStandard._read(JsonReader json) => ShadowStandard(
    color: StandardValue.read(json.raw('color') ?? (throw json.missing('color')), path: json.pathOf('color')),
    x: json.optionalNumber('x') ?? 0,
    y: json.optionalNumber('y') ?? 0,
    blur: json.optionalNumber('blur') ?? 0,
    spread: json.optionalNumber('spread') ?? 0,
  );

  String _dartSource(TokenResolver tokens, {required bool isThemeStatic}) {
    const number = StandardValue._number;
    return <String>[
      'color: ${color.dartSource(tokens: tokens, isThemeStatic: isThemeStatic)}',
      'offset: const Offset(${number(x)}, ${number(y)})',
      if (blur != 0) 'blurRadius: ${number(blur)}',
      if (spread != 0) 'spreadRadius: ${number(spread)}',
    ].join(', ');
  }

  Map<String, Object?> _toJson() => <String, Object?>{
    'color': color.toJson(),
    if (x != 0) 'x': x,
    if (y != 0) 'y': y,
    if (blur != 0) 'blur': blur,
    if (spread != 0) 'spread': spread,
  };

  @override
  void props(ParityProps props) => props
    ..value('color', color)
    ..value('x', x)
    ..value('y', y)
    ..value('blur', blur)
    ..value('spread', spread);
}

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
  void props(ParityProps props) => props.value('shadows', shadows);
}

/// Space around the four sides, written `{"insets": {"all": 16}}`, `{"insets": {"left": 16, "top": 8}}`, or by the
/// start and the end of the reading, `{"insets": {"start": 16, "end": 8}}`, which follows a right-to-left language.
final class InsetsStandard extends StandardValue {
  /// The space on the left, or on the start when [isDirectional].
  final num left;

  /// The space on the top.
  final num top;

  /// The space on the right, or on the end when [isDirectional].
  final num right;

  /// The space on the bottom.
  final num bottom;

  /// Whether [left] and [right] are the start and the end of the reading.
  final bool isDirectional;

  /// The space [left], [top], [right] and [bottom].
  const InsetsStandard({required this.left, required this.top, required this.right, required this.bottom})
    : isDirectional = false;

  /// The space [start], [top], [end] and [bottom], the start and the end following the reading.
  const InsetsStandard.directional({required num start, required this.top, required num end, required this.bottom})
    : left = start,
      right = end,
      isDirectional = true;

  /// The same space [value] on every side.
  const InsetsStandard.all(num value) : this(left: value, top: value, right: value, bottom: value);

  factory InsetsStandard._read(JsonReader json) {
    final insets = json.object('insets');
    final all = insets.optionalNumber('all');
    if (all != null) return InsetsStandard.all(all);
    num side(String key) => insets.optionalNumber(key) ?? 0;
    if (insets.has('start') || insets.has('end')) {
      return InsetsStandard.directional(
        start: side('start'),
        top: side('top'),
        end: side('end'),
        bottom: side('bottom'),
      );
    }
    return InsetsStandard(left: side('left'), top: side('top'), right: side('right'), bottom: side('bottom'));
  }

  bool get _isEven => left == top && top == right && right == bottom;

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final prefix = StandardValue._const(this, isInConstant: isInConstant);
    const number = StandardValue._number;
    if (_isEven) return '${prefix}EdgeInsets.all(${number(left)})';
    final sides = <num>[left, top, right, bottom].map(number).join(', ');
    return isDirectional ? '${prefix}EdgeInsetsDirectional.fromSTEB($sides)' : '${prefix}EdgeInsets.fromLTRB($sides)';
  }

  @override
  Object toJson() => <String, Object?>{
    'insets': _isEven
        ? <String, Object?>{'all': left}
        : isDirectional
        ? <String, Object?>{'start': left, 'top': top, 'end': right, 'bottom': bottom}
        : <String, Object?>{'left': left, 'top': top, 'right': right, 'bottom': bottom},
  };

  @override
  void props(ParityProps props) => props
    ..value('left', left)
    ..value('top', top)
    ..value('right', right)
    ..value('bottom', bottom)
    ..value('isDirectional', isDirectional);
}

/// An object built field by field, such as a facet of a style or the states of a value, written
/// `{"object": {"type": "EffectsFacet", "fields": {"opacity": ...}}}`.
///
/// A style is one: its fields are its facets, each an object whose fields hold values, or `States` and `StateValues`
/// whose fields are the states, so that an editor can change any of them on its own.
final class ObjectStandard extends StandardValue {
  /// The class, such as `SurfaceStyle`, or the class that holds [constructor], such as `MotionSpec`.
  final String type;

  /// The named constructor, such as `themed`, or null for the unnamed one.
  final String? constructor;

  /// The values given without their name, in their order.
  final List<StandardValue> positional;

  /// The values given by name, in the order they are written.
  final Map<String, StandardValue> fields;

  /// An object of [type].
  const ObjectStandard({
    required this.type,
    this.constructor,
    this.positional = const <StandardValue>[],
    this.fields = const <String, StandardValue>{},
  });

  factory ObjectStandard._read(JsonReader json) {
    final object = json.object('object');
    final positional = object.raw('positional') ?? const <Object?>[];
    if (positional is! List<Object?>) {
      throw SpecFormatException(
        code: SpecErrorCode.notAList,
        path: object.pathOf('positional'),
        message: 'expected a list.',
      );
    }
    final fields = object.optionalObject('fields');
    return ObjectStandard(
      type: object.string('type'),
      constructor: object.optionalString('constructor'),
      positional: <StandardValue>[
        for (var index = 0; index < positional.length; index++)
          StandardValue.read(positional[index], path: '${object.pathOf('positional')}[$index]'),
      ],
      fields: <String, StandardValue>{
        if (fields != null)
          for (final key in fields.keys) key: StandardValue.read(fields.raw(key), path: fields.pathOf(key)),
      },
    );
  }

  List<StandardValue> get _values => <StandardValue>[...positional, ...fields.values];

  @override
  bool get isConstant => _values.every((value) => value.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      for (final value in positional)
        value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner),
      for (final MapEntry(:key, :value) in fields.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)}',
    ];
    final name = constructor == null ? type : '$type.$constructor';
    return '${StandardValue._const(this, isInConstant: isInConstant)}$name(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'object': <String, Object?>{
      'type': type,
      if (constructor case final constructor?) 'constructor': constructor,
      if (positional.isNotEmpty) 'positional': <Object>[for (final value in positional) value.toJson()],
      if (fields.isNotEmpty)
        'fields': <String, Object?>{for (final MapEntry(:key, :value) in fields.entries) key: value.toJson()},
    },
  };

  @override
  List<StandardValue> get children => _values;

  @override
  List<ObjectStandard> get objects => <ObjectStandard>[this, ...super.objects];

  @override
  ObjectStandard resolvedFor(HostPlatform platform) => ObjectStandard(
    type: type,
    constructor: constructor,
    positional: <StandardValue>[for (final value in positional) value.resolvedFor(platform)],
    fields: <String, StandardValue>{
      for (final MapEntry(:key, :value) in fields.entries) key: value.resolvedFor(platform),
    },
  );

  @override
  ObjectStandard wrappedFor(PlatformFamily family) => ObjectStandard(
    type: type,
    constructor: constructor,
    positional: <StandardValue>[for (final value in positional) value.wrappedFor(family)],
    fields: <String, StandardValue>{for (final MapEntry(:key, :value) in fields.entries) key: value.wrappedFor(family)},
  );

  @override
  void props(ParityProps props) => props
    ..value('type', type)
    ..value('constructor', constructor)
    ..value('positional', positional)
    ..value('fields', fields);
}

/// A list of values of one type, written `{"list": {"type": "FeedbackEffect", "items": [...]}}`.
final class ListStandard extends StandardValue {
  /// The type of the items, such as `FeedbackEffect`.
  final String type;

  /// The items, in their order.
  final List<StandardValue> items;

  /// A list of [items] of [type].
  const ListStandard({required this.type, required this.items});

  factory ListStandard._read(JsonReader json) {
    final list = json.object('list');
    final items = list.raw('items');
    if (items is! List<Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAList, path: list.pathOf('items'), message: 'expected a list.');
    }
    return ListStandard(
      type: list.string('type'),
      items: <StandardValue>[
        for (var index = 0; index < items.length; index++)
          StandardValue.read(items[index], path: '${list.pathOf('items')}[$index]'),
      ],
    );
  }

  @override
  bool get isConstant => items.every((item) => item.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final values = items
        .map((item) => item.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner))
        .join(', ');
    return '${StandardValue._const(this, isInConstant: isInConstant)}<$type>[$values]';
  }

  @override
  Object toJson() => <String, Object?>{
    'list': <String, Object?>{
      'type': type,
      'items': <Object>[for (final item in items) item.toJson()],
    },
  };

  @override
  List<StandardValue> get children => items;

  @override
  ListStandard resolvedFor(HostPlatform platform) =>
      ListStandard(type: type, items: <StandardValue>[for (final item in items) item.resolvedFor(platform)]);

  @override
  ListStandard wrappedFor(PlatformFamily family) =>
      ListStandard(type: type, items: <StandardValue>[for (final item in items) item.wrappedFor(family)]);

  @override
  void props(ParityProps props) => props
    ..value('type', type)
    ..value('items', items);
}

/// A linear, radial or sweep gradient of colors, written
/// `{"gradient": {"kind": "linear", "colors": [...], "stops": [0, 1], "fields": {"begin": {"code": "..."}}}}`.
///
/// [fields] hold the other arguments of its Flutter class, such as `begin` and `end`, `center` and `radius`, or
/// `startAngle` and `endAngle`, and `tileMode`.
final class GradientStandard extends StandardValue {
  /// The kinds of gradients.
  static const List<String> kinds = <String>['linear', 'radial', 'sweep'];

  /// The kind, one of [kinds].
  final String kind;

  /// The colors, in their order, each a color or a token.
  final List<StandardValue> colors;

  /// Where each color sits, from 0 to 1, or empty to spread them evenly.
  final List<num> stops;

  /// The other arguments, by name.
  final Map<String, StandardValue> fields;

  /// A gradient of [kind] through [colors].
  const GradientStandard({
    required this.kind,
    required this.colors,
    this.stops = const <num>[],
    this.fields = const <String, StandardValue>{},
  });

  factory GradientStandard._read(JsonReader json) {
    final gradient = json.object('gradient');
    final kind = gradient.string('kind');
    if (!kinds.contains(kind)) {
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: gradient.pathOf('kind'),
        message: 'expected one of ${kinds.join(', ')}.',
      );
    }
    final stops = gradient.raw('stops') ?? const <Object?>[];
    if (stops is! List<Object?> || stops.any((stop) => stop is! num)) {
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: gradient.pathOf('stops'),
        message: 'expected a list of numbers.',
      );
    }
    return GradientStandard(
      kind: kind,
      colors: StandardValue._list(gradient, 'colors'),
      stops: <num>[for (final stop in stops) stop! as num],
      fields: StandardValue._map(gradient.optionalObject('fields')),
    );
  }

  @override
  bool get isConstant => colors.every((color) => color.isConstant) && fields.values.every((value) => value.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      'colors: <Color>[${colors.map((color) => color.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)).join(', ')}]',
      if (stops.isNotEmpty) 'stops: <double>[${stops.map(StandardValue._number).join(', ')}]',
      for (final MapEntry(:key, :value) in fields.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)}',
    ];
    final name = '${kind[0].toUpperCase()}${kind.substring(1)}Gradient';
    return '${StandardValue._const(this, isInConstant: isInConstant)}$name(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'gradient': <String, Object?>{
      'kind': kind,
      'colors': <Object>[for (final color in colors) color.toJson()],
      if (stops.isNotEmpty) 'stops': stops,
      if (fields.isNotEmpty) 'fields': StandardValue._mapJson(fields),
    },
  };

  @override
  List<StandardValue> get children => <StandardValue>[...colors, ...fields.values];

  @override
  void props(ParityProps props) => props
    ..value('kind', kind)
    ..value('colors', colors)
    ..value('stops', stops)
    ..value('fields', fields);
}

/// A file of the app, such as an image, named by its path in the assets the build generates, written
/// `{"asset": "images.logo"}`.
final class AssetStandard extends StandardValue {
  /// The path of the asset, such as `images.logo`.
  final String path;

  /// The asset at [path].
  const AssetStandard(this.path);

  factory AssetStandard._read(JsonReader json) => AssetStandard(json.string('asset'));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      'Assets.$path';

  @override
  Object toJson() => <String, Object?>{'asset': path};

  @override
  void props(ParityProps props) => props.value('path', path);
}

/// An icon of the family of the app, by name, written `{"icon": "add"}`.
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
  void props(ParityProps props) => props.value('name', name);
}

/// A text the app translates, by its key, with the values it takes, written
/// `{"string": "task.count", "arguments": {"count": {"bind": "state.count"}}}`.
final class StringStandard extends StandardValue {
  /// The key of the text, such as `task.save`.
  final String key;

  /// The values the text takes, by name.
  final Map<String, StandardValue> arguments;

  /// The text of [key].
  const StringStandard(this.key, {this.arguments = const <String, StandardValue>{}});

  factory StringStandard._read(JsonReader json) =>
      StringStandard(json.string('string'), arguments: StandardValue._map(json.optionalObject('arguments')));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final getter = key;
    if (arguments.isEmpty) return 'Strings.of(context).$getter';
    final values = <String>[
      for (final MapEntry(:key, :value) in arguments.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic)}',
    ];
    return 'Strings.of(context).$getter(${values.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'string': key,
    if (arguments.isNotEmpty) 'arguments': StandardValue._mapJson(arguments),
  };

  @override
  List<StandardValue> get children => arguments.values.toList();

  @override
  void props(ParityProps props) => props
    ..value('key', key)
    ..value('arguments', arguments);
}

/// A value read from the provider of a view or from a parameter of a component, by its path, written
/// `{"bind": "state.title"}` or `{"bind": "label"}`.
final class BindStandard extends StandardValue {
  /// The path of the value, such as `state.title`.
  final String path;

  /// The value at [path].
  const BindStandard(this.path);

  factory BindStandard._read(JsonReader json) => BindStandard(json.string('bind'));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) => path;

  @override
  Object toJson() => <String, Object?>{'bind': path};

  @override
  void props(ParityProps props) => props.value('path', path);
}

/// A callback that calls one method of the provider, written
/// `{"action": {"method": "openTask", "isContextPassed": true, "isValuePassed": false}}`.
///
/// The method gets the `BuildContext` when it navigates, and the value the callback gives, such as the new value of a
/// switch, when [isValuePassed].
final class ActionStandard extends StandardValue {
  /// The name of the method of the provider, such as `save`.
  final String method;

  /// Whether the method takes the `BuildContext`, to navigate.
  final bool isContextPassed;

  /// Whether the method takes the value the callback gives.
  final bool isValuePassed;

  /// A call of [method].
  const ActionStandard(this.method, {this.isContextPassed = false, this.isValuePassed = false});

  factory ActionStandard._read(JsonReader json) {
    final action = json.object('action');
    return ActionStandard(
      action.string('method'),
      isContextPassed: action.flag('isContextPassed'),
      isValuePassed: action.flag('isValuePassed'),
    );
  }

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final arguments = <String>[if (isContextPassed) 'context', if (isValuePassed) 'value'].join(', ');
    return '(${isValuePassed ? 'value' : ''}) => provider.$method($arguments)';
  }

  @override
  Object toJson() => <String, Object?>{
    'action': <String, Object?>{
      'method': method,
      if (isContextPassed) 'isContextPassed': true,
      if (isValuePassed) 'isValuePassed': true,
    },
  };

  @override
  void props(ParityProps props) => props
    ..value('method', method)
    ..value('isContextPassed', isContextPassed)
    ..value('isValuePassed', isValuePassed);
}

/// An instance of a component of the description, with its parameters and the facets it sets over its own, written
/// `{"instance": {"component": "TaskRow", "parameters": {"title": {"bind": "task.title"}}}}`.
final class InstanceStandard extends StandardValue {
  /// The name of the component, such as `TaskRow`.
  final String component;

  /// The values of its parameters, by name.
  final Map<String, StandardValue> parameters;

  /// The values of its facets set over its own, by facet.
  final Map<String, StandardValue> facets;

  /// An instance of [component].
  const InstanceStandard(
    this.component, {
    this.parameters = const <String, StandardValue>{},
    this.facets = const <String, StandardValue>{},
  });

  factory InstanceStandard._read(JsonReader json) {
    final instance = json.object('instance');
    return InstanceStandard(
      instance.string('component'),
      parameters: StandardValue._map(instance.optionalObject('parameters')),
      facets: StandardValue._map(instance.optionalObject('facets')),
    );
  }

  List<StandardValue> get _values => <StandardValue>[...parameters.values, ...facets.values];

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final arguments = <String>[
      for (final MapEntry(:key, :value) in <String, StandardValue>{...parameters, ...facets}.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic)}',
    ];
    return '$component(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'instance': <String, Object?>{
      'component': component,
      if (parameters.isNotEmpty) 'parameters': StandardValue._mapJson(parameters),
      if (facets.isNotEmpty) 'facets': StandardValue._mapJson(facets),
    },
  };

  @override
  List<StandardValue> get children => _values;

  @override
  void props(ParityProps props) => props
    ..value('component', component)
    ..value('parameters', parameters)
    ..value('facets', facets);
}

/// A value for each class of width of the window, written `{"responsive": {"compact": 16, "expanded": 24}}`.
///
/// A class without a value takes the one of the class below it.
final class ResponsiveStandard extends StandardValue {
  /// The classes of width, from the narrowest.
  static const List<String> sizeClasses = <String>['compact', 'medium', 'expanded', 'large', 'extraLarge'];

  /// The value of each class, by class; `compact` is required.
  final Map<String, StandardValue> values;

  /// The values of each class.
  const ResponsiveStandard(this.values);

  factory ResponsiveStandard._read(JsonReader json) {
    final responsive = json.object('responsive');
    if (!responsive.has('compact')) throw responsive.missing('compact');
    return ResponsiveStandard(<String, StandardValue>{
      for (final key in sizeClasses)
        if (responsive.has(key)) key: StandardValue.read(responsive.raw(key), path: responsive.pathOf(key)),
    });
  }

  @override
  bool get isConstant => values.values.every((value) => value.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      for (final MapEntry(:key, :value) in values.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)}',
    ];
    return '${StandardValue._const(this, isInConstant: isInConstant)}Responsive(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{'responsive': StandardValue._mapJson(values)};

  @override
  List<StandardValue> get children => values.values.toList();

  @override
  void props(ParityProps props) => props.value('values', values);
}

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
  StandardValue get color => ownColor ?? TokenStandard(tokenPath!);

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
    ..value('tokenPath', tokenPath)
    ..value('ownColor', ownColor);
}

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
  const ImageStandard(this.asset, {this.dark, this.tinted});

  factory ImageStandard._read(JsonReader json) {
    final image = json.object('image');
    return ImageStandard(
      image.string('asset'),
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
    ..value('asset', asset)
    ..value('dark', dark)
    ..value('tinted', tinted);
}

/// A vector image of the app, an SVG that becomes a vector drawable on Android, written `{"vector": "images.logo"}`.
final class VectorStandard extends StandardValue {
  /// The path of the asset, such as `images.logo`.
  final String asset;

  /// The vector [asset].
  const VectorStandard(this.asset);

  factory VectorStandard._read(JsonReader json) => VectorStandard(json.string('vector'));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      'Assets.$asset';

  @override
  Object toJson() => <String, Object?>{'vector': asset};

  @override
  void props(ParityProps props) => props.value('asset', asset);
}

/// A text a native file shows in the language of the user, such as the name of the app or the reason it asks for
/// the camera, written `{"localized": {"key": "app.cameraReason"}}` to take it from the strings of the app, or
/// `{"localized": {"texts": {"en": "Scan a code", "fr": "Scanner un code"}}}`.
final class LocalizedStandard extends StandardValue {
  /// The key of the text in the strings of the app, or null when [texts] give it.
  final String? key;

  /// The text in each language, by the code of the language, empty when [key] gives it.
  final Map<String, String> texts;

  /// The text of [key] in the strings of the app.
  const LocalizedStandard.key(String this.key) : texts = const <String, String>{};

  /// The text in each language of [texts].
  const LocalizedStandard.texts(this.texts) : key = null;

  factory LocalizedStandard._read(JsonReader json) {
    final localized = json.object('localized');
    final texts = localized.optionalObject('texts');
    if (texts == null) return LocalizedStandard.key(localized.string('key'));
    return LocalizedStandard.texts(<String, String>{
      for (final language in texts.keys) language: texts.string(language),
    });
  }

  @override
  bool get isConstant => key == null;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    if (key case final value?) return 'Strings.of(context).$value';
    final entries = <String>[for (final MapEntry(:key, :value) in texts.entries) "'$key': ${_quote(value)}"];
    return '${StandardValue._const(this, isInConstant: isInConstant)}<String, String>{${entries.join(', ')}}';
  }

  static String _quote(String text) => "'${text.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";

  @override
  Object toJson() => <String, Object?>{
    'localized': key == null ? <String, Object?>{'texts': texts} : <String, Object?>{'key': key},
  };

  @override
  void props(ParityProps props) => props
    ..value('key', key)
    ..value('texts', texts);
}

/// A design choice made per platform of a family, as `ThemeFont` gives a font for Android and one for iOS, written
/// `{"perPlatform": {"type": "LaunchIcon", "values": {"android": ..., "ios": ...}}}`.
///
/// The app never holds a value per platform otherwise; this is kept for what each system draws its own way.
final class PerPlatformStandard extends StandardValue {
  /// The class that takes the values, such as `ThemeFont`.
  final String type;

  /// The value of each platform, by platform.
  final Map<HostPlatform, StandardValue> values;

  /// A [type] built from [values].
  const PerPlatformStandard({required this.type, required this.values});

  factory PerPlatformStandard._read(JsonReader json) {
    final perPlatform = json.object('perPlatform');
    return PerPlatformStandard(
      type: perPlatform.string('type'),
      values: readPlatformMap(
        perPlatform,
        'values',
        (map, key) => StandardValue.read(map.raw(key), path: map.pathOf(key)),
      ),
    );
  }

  @override
  bool get isConstant => values.values.every((value) => value.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      for (final MapEntry(:key, :value) in values.entries)
        '${key.name}: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner)}',
    ];
    return '${StandardValue._const(this, isInConstant: isInConstant)}$type(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'perPlatform': <String, Object?>{'type': type, 'values': platformMapJson(values, (value) => value.toJson())},
  };

  @override
  List<StandardValue> get children => values.values.toList();

  @override
  void props(ParityProps props) => props
    ..value('type', type)
    ..value('values', values);
}

/// A width and a height in logical pixels, written `{"size": {"width": 1280, "height": 800}}`.
final class SizeStandard extends StandardValue {
  /// The width.
  final num width;

  /// The height.
  final num height;

  /// A size of [width] by [height].
  const SizeStandard({required this.width, required this.height});

  factory SizeStandard._read(JsonReader json) {
    final size = json.object('size');
    return SizeStandard(
      width: size.optionalNumber('width') ?? (throw size.missing('width')),
      height: size.optionalNumber('height') ?? (throw size.missing('height')),
    );
  }

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(this, isInConstant: isInConstant)}Size(${StandardValue._number(width)}, '
      '${StandardValue._number(height)})';

  @override
  Object toJson() => <String, Object?>{
    'size': <String, Object?>{'width': width, 'height': height},
  };

  @override
  void props(ParityProps props) => props
    ..value('width', width)
    ..value('height', height);
}

/// A point in logical pixels, across then down, written `{"point": {"x": 0, "y": 28}}`.
final class PointStandard extends StandardValue {
  /// The distance across.
  final num x;

  /// The distance down.
  final num y;

  /// The point at [x] and [y].
  const PointStandard({required this.x, required this.y});

  factory PointStandard._read(JsonReader json) {
    final point = json.object('point');
    return PointStandard(x: point.optionalNumber('x') ?? 0, y: point.optionalNumber('y') ?? 0);
  }

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(this, isInConstant: isInConstant)}Offset(${StandardValue._number(x)}, '
      '${StandardValue._number(y)})';

  @override
  Object toJson() => <String, Object?>{
    'point': <String, Object?>{'x': x, 'y': y},
  };

  @override
  void props(ParityProps props) => props
    ..value('x', x)
    ..value('y', y);
}

/// Several values of one enum, such as the orientations an app allows, written
/// `{"enumSet": {"type": "Orientation", "values": ["portrait", "landscape"]}}`.
final class EnumSetStandard extends StandardValue {
  /// The enum, such as `Orientation`.
  final String type;

  /// The values, without repeats, in their order.
  final List<String> values;

  /// The [values] of [type].
  const EnumSetStandard({required this.type, required this.values});

  factory EnumSetStandard._read(JsonReader json) {
    final set = json.object('enumSet');
    return EnumSetStandard(type: set.string('type'), values: set.strings('values'));
  }

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      '${StandardValue._const(this, isInConstant: isInConstant)}<$type>[${values.map((value) => '$type.$value').join(', ')}]';

  @override
  Object toJson() => <String, Object?>{
    'enumSet': <String, Object?>{'type': type, 'values': values},
  };

  @override
  void props(ParityProps props) => props
    ..value('type', type)
    ..value('values', values);
}

/// A file copied into the project as it is, such as the `.icon` Icon Composer makes, written
/// `{"file": "assets/app/AppIcon.icon"}`.
final class FileStandard extends StandardValue {
  /// The path of the file, from the root of the project.
  final String path;

  /// The file at [path].
  const FileStandard(this.path);

  factory FileStandard._read(JsonReader json) => FileStandard(json.string('file'));

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      "'$path'";

  @override
  Object toJson() => <String, Object?>{'file': path};

  @override
  void props(ParityProps props) => props.value('path', path);
}

/// A value written once per platform of a family in its widget catalogue, such as the scale of a pressed button,
/// written `{"android": 0.96, "ios": 0.96}` in `mobile` and `{"macos": 1, "windows": 1, "linux": 1}` in `desktop`.
///
/// Each value the user can set is written for every platform of the family, even when they are the same, so that
/// each platform can change it on its own. The map is put around each value that is not an object nor a list: a
/// number, a token, a color, a font and the others. `{"all": ...}` is not a platform map: it names no platform, and
/// `FamilyCatalogue.problemsAgainst` finds it:
///
/// ```json
/// "scale": {"android": 0.96, "ios": 0.96},
/// "radius": {"android": {"token": "radii.medium"}, "ios": {"token": "radii.large"}}
/// ```
///
/// [resolvedFor] gives the value of one platform, and [wrappedFor] writes a value for every platform of a family.
final class PlatformMapStandard extends StandardValue {
  /// The value of each platform, by the name of the platform, such as `android`, in the order they are written.
  ///
  /// A key that is not the name of a platform, such as `all`, is kept as it is read so that it can be found and named.
  final Map<String, StandardValue> values;

  /// The values [values], by platform.
  const PlatformMapStandard(this.values);

  factory PlatformMapStandard._read(JsonReader json) => PlatformMapStandard(StandardValue._map(json));

  static bool _isPlatformMap(Map<String, Object?> map) =>
      map.keys.any((key) => key == 'all' || JsonReader.enumNamed(key, HostPlatform.values) != null);

  /// The value of [platform], or null when the map gives none.
  StandardValue? valueOn(HostPlatform platform) => values[platform.name];

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      throw UnsupportedError('A value per platform is written as Dart once resolvedFor one platform.');

  @override
  Object toJson() => StandardValue._mapJson(values);

  @override
  List<StandardValue> get children => values.values.toList();

  @override
  void props(ParityProps props) => props.value('values', values);
}

/// A value of a kind a newer version of the format added, kept as it was read so that it is written back unchanged.
///
/// This version cannot write it as Dart: a tool that meets one asks for a newer fiber_app_spec.
final class UnknownStandard extends StandardValue {
  /// The JSON of the value.
  final Map<String, Object?> json;

  /// The value written [json].
  const UnknownStandard(this.json);

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) =>
      throw UnsupportedError('A newer fiber_app_spec writes the value ${jsonEncode(json)}.');

  @override
  Object toJson() => json;

  @override
  void props(ParityProps props) => props.value('json', json);
}

/// A value written as Dart, for what the other values cannot say, written `{"code": "..."}`.
final class CodeStandard extends StandardValue {
  /// The Dart expression.
  final String code;

  /// The value [code].
  const CodeStandard(this.code);

  factory CodeStandard._read(JsonReader json) => CodeStandard(json.string('code'));

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) => code;

  @override
  Object toJson() => <String, Object?>{'code': code};

  @override
  void props(ParityProps props) => props.value('code', code);
}
