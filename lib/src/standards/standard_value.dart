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

import 'package:fiber_app_spec/src/format/errors/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/errors/spec_format_exception.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/standards/token_resolver.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

part 'bindings/action_standard.dart';
part 'bindings/bind_standard.dart';
part 'bindings/instance_standard.dart';
part 'colors/brand_standard.dart';
part 'colors/color_ref_standard.dart';
part 'colors/color_standard.dart';
part 'colors/gradient_standard.dart';
part 'geometry/insets_standard.dart';
part 'geometry/point_standard.dart';
part 'geometry/size_standard.dart';
part 'media/asset_standard.dart';
part 'media/file_standard.dart';
part 'media/icon_standard.dart';
part 'media/image_standard.dart';
part 'media/vector_standard.dart';
part 'motion/cubic_standard.dart';
part 'motion/duration_standard.dart';
part 'scalars/bool_standard.dart';
part 'scalars/code_standard.dart';
part 'scalars/enum_set_standard.dart';
part 'scalars/enum_standard.dart';
part 'scalars/number_standard.dart';
part 'scalars/unknown_standard.dart';
part 'shadows/shadow_standard.dart';
part 'shadows/shadows_standard.dart';
part 'structures/list_standard.dart';
part 'structures/object_standard.dart';
part 'structures/platform_map_standard.dart';
part 'structures/responsive_standard.dart';
part 'text/font_standard.dart';
part 'text/localized_standard.dart';
part 'text/string_standard.dart';
part 'tokens/token_standard.dart';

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
        'size': SizeStandard._read,
        'point': PointStandard._read,
        'enumSet': EnumSetStandard._read,
        'file': FileStandard._read,
        'object': ObjectStandard._read,
        'list': ListStandard._read,
        'code': CodeStandard._read,
      };

  /// A value of a subclass.
  const StandardValue();

  /// Reads the value [json], found at [path] of a description.
  @internal
  factory StandardValue.read({required Object? json, required String path}) {
    switch (json) {
      case final bool isTrue:
        return BoolStandard(isTrue);
      case final num value:
        return NumberStandard(value);
      case final Map<String, Object?> map:
        final reader = JsonReader.at(json: map, path: path);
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

  /// Whether the value is a constant of Dart, so that `const` can be written before it.
  bool get isConstant;

  /// The value as Dart writes it, the tokens it names written through [tokens].
  ///
  /// Inside a constant, where `const` is already written, set [isInConstant] so that it is not written again. Set
  /// [isThemeStatic] to read each token through the parts `Theme` holds, as a generated widget does:
  ///
  /// ```dart
  /// const TokenStandard(path: 'spacing.small').dartSource(tokens: Spec.current.tokenClassOf); // 'const Spacing().small'
  /// const TokenStandard(path: 'spacing.small').dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true); // 'Theme.spacing.small'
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

  static String _const({required StandardValue value, required bool isInConstant}) =>
      value.isConstant && !isInConstant ? 'const ' : '';

  static List<StandardValue> _list({required JsonReader json, required String key}) {
    final items = json.raw(key);
    if (items is! List<Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAList, path: json.pathOf(key), message: 'expected a list.');
    }
    return <StandardValue>[
      for (var index = 0; index < items.length; index++)
        StandardValue.read(json: items[index], path: '${json.pathOf(key)}[$index]'),
    ];
  }

  static Map<String, StandardValue> _map(JsonReader? json) => <String, StandardValue>{
    if (json != null)
      for (final key in json.keys) key: StandardValue.read(json: json.raw(key), path: json.pathOf(key)),
  };

  static Map<String, Object?> _mapJson(Map<String, StandardValue> values) => <String, Object?>{
    for (final MapEntry(:key, :value) in values.entries) key: value.toJson(),
  };

  static String _number(num value) => value is double && value == value.roundToDouble() && value.abs() < 1e15
      ? value.toInt().toString()
      : value.toString();
}
