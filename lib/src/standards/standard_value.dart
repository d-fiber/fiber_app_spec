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
import 'package:fiber_spec/src/format/spec_error_code.dart';
import 'package:fiber_spec/src/format/spec_format_exception.dart';
import 'package:fiber_spec/src/standards/token_resolver.dart';
import 'package:meta/meta.dart';

/// A value a new app starts with, such as the 16 of the `medium` spacing or the style of the `pressable` surfaces.
///
/// `fiber create` writes it with [dartSource], and Fiber Forge shows it as the starting point of an editor. A value
/// that names a token of the theme, such as `colors.shadow.primary`, is written through the class that holds it:
///
/// ```dart
/// final medium = Spec.current.themePartNamed('spacing')!.fieldNamed('medium')!;
/// medium.standardFor(PlatformFamily.mobile)!.dartSource(tokens: Spec.current.tokenClassOf); // '16'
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
        'object': ObjectStandard._read,
        'list': ListStandard._read,
        'code': CodeStandard._read,
      };

  /// Whether the value is a constant of Dart, so that `const` can be written before it.
  bool get isConstant;

  /// The value as Dart writes it, the tokens it names written through [tokens].
  ///
  /// Inside a constant, where `const` is already written, set [isInConstant] so that it is not written again.
  String dartSource({required TokenResolver tokens, bool isInConstant = false});

  /// The value as the JSON of a description writes it.
  Object toJson();

  /// The tokens of the theme the value names, such as `interaction.pressed`, in the order they come.
  List<String> get tokens => const <String>[];

  /// The objects the value builds, itself included, in the order they come.
  List<ObjectStandard> get objects => const <ObjectStandard>[];

  static String _const(StandardValue value, {required bool isInConstant}) =>
      value.isConstant && !isInConstant ? 'const ' : '';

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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) => StandardValue._number(value);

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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) => '$value';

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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) => '$type.$value';

  @override
  Object toJson() => <String, Object?>{'enum': '$type.$value'};

  @override
  void props(ParityProps props) => props
    ..value('type', type)
    ..value('value', value);
}

/// A color in light mode and in dark mode, each an ARGB number, written
/// `{"color": {"light": "0xFFFA062B", "dark": "0xFFFA062B"}}`.
final class ColorStandard extends StandardValue {
  /// The color in light mode, such as `0xFFFA062B`.
  final int light;

  /// The color in dark mode.
  final int dark;

  /// The color [light] in light mode and [dark] in dark mode.
  const ColorStandard({required this.light, required this.dark});

  factory ColorStandard._read(JsonReader json) {
    final colors = json.object('color');
    return ColorStandard(light: _argb(colors, 'light'), dark: _argb(colors, 'dark'));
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

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) =>
      'const ThemeColor(light: Color(${_hex(light)}), dark: Color(${_hex(dark)})).color';

  @override
  Object toJson() => <String, Object?>{
    'color': <String, Object?>{'light': _hex(light), 'dark': _hex(dark)},
  };

  @override
  void props(ParityProps props) => props
    ..value('light', light)
    ..value('dark', dark);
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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) =>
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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) {
    final className = tokens(path) ?? (throw ArgumentError.value(path, 'path', 'is not a known token'));
    final token = 'const $className().${path.substring(path.lastIndexOf('.') + 1)}';
    return switch (alpha) {
      final alpha? => '$token.withValues(alpha: ${alpha.dartSource(tokens: tokens)})',
      null => token,
    };
  }

  @override
  Object toJson() => <String, Object?>{'token': path, if (alpha case final alpha?) 'alpha': alpha.toJson()};

  @override
  List<String> get tokens => <String>[path, ...?alpha?.tokens];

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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) =>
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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) =>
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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) {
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

  String _dartSource(TokenResolver tokens) {
    const number = StandardValue._number;
    return <String>[
      'color: ${color.dartSource(tokens: tokens)}',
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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) =>
      '<BoxShadow>[${shadows.map((shadow) => 'BoxShadow(${shadow._dartSource(tokens)})').join(', ')}]';

  @override
  Object toJson() => <String, Object?>{
    'shadows': <Map<String, Object?>>[for (final shadow in shadows) shadow._toJson()],
  };

  @override
  List<String> get tokens => <String>[for (final shadow in shadows) ...shadow.color.tokens];

  @override
  void props(ParityProps props) => props.value('shadows', shadows);
}

/// Space around the four sides, written `{"insets": {"all": 16}}` or
/// `{"insets": {"left": 16, "top": 8, "right": 16, "bottom": 8}}`.
final class InsetsStandard extends StandardValue {
  /// The space on the left.
  final num left;

  /// The space on the top.
  final num top;

  /// The space on the right.
  final num right;

  /// The space on the bottom.
  final num bottom;

  /// The space [left], [top], [right] and [bottom].
  const InsetsStandard({required this.left, required this.top, required this.right, required this.bottom});

  /// The same space [value] on every side.
  const InsetsStandard.all(num value) : this(left: value, top: value, right: value, bottom: value);

  factory InsetsStandard._read(JsonReader json) {
    final insets = json.object('insets');
    final all = insets.optionalNumber('all');
    if (all != null) return InsetsStandard.all(all);
    num side(String key) => insets.optionalNumber(key) ?? 0;
    return InsetsStandard(left: side('left'), top: side('top'), right: side('right'), bottom: side('bottom'));
  }

  bool get _isEven => left == top && top == right && right == bottom;

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) {
    final prefix = StandardValue._const(this, isInConstant: isInConstant);
    const number = StandardValue._number;
    if (_isEven) return '${prefix}EdgeInsets.all(${number(left)})';
    return '${prefix}EdgeInsets.fromLTRB(${<num>[left, top, right, bottom].map(number).join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'insets': _isEven
        ? <String, Object?>{'all': left}
        : <String, Object?>{'left': left, 'top': top, 'right': right, 'bottom': bottom},
  };

  @override
  void props(ParityProps props) => props
    ..value('left', left)
    ..value('top', top)
    ..value('right', right)
    ..value('bottom', bottom);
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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) {
    final isInner = isInConstant || isConstant;
    final arguments = <String>[
      for (final value in positional) value.dartSource(tokens: tokens, isInConstant: isInner),
      for (final MapEntry(:key, :value) in fields.entries)
        '$key: ${value.dartSource(tokens: tokens, isInConstant: isInner)}',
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
  List<String> get tokens => <String>[for (final value in _values) ...value.tokens];

  @override
  List<ObjectStandard> get objects => <ObjectStandard>[this, for (final value in _values) ...value.objects];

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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) {
    final isInner = isInConstant || isConstant;
    final values = items.map((item) => item.dartSource(tokens: tokens, isInConstant: isInner)).join(', ');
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
  List<String> get tokens => <String>[for (final item in items) ...item.tokens];

  @override
  List<ObjectStandard> get objects => <ObjectStandard>[for (final item in items) ...item.objects];

  @override
  void props(ParityProps props) => props
    ..value('type', type)
    ..value('items', items);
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
  String dartSource({required TokenResolver tokens, bool isInConstant = false}) => code;

  @override
  Object toJson() => <String, Object?>{'code': code};

  @override
  void props(ParityProps props) => props.value('code', code);
}
