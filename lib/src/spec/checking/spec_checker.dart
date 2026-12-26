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

import 'package:fiber_app_spec/src/app/app_spec.dart';
import 'package:fiber_app_spec/src/fields/defaults/spec_default.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/platforms/availability.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/theme/theme_part_spec.dart';
import 'package:fiber_app_spec/src/theme/token_class.dart';
import 'package:fiber_app_spec/src/types/type_spec.dart';
import 'package:fiber_app_spec/src/values/enums/enum_spec.dart';
import 'package:fiber_app_spec/src/values/value_kind.dart';
import 'package:fiber_app_spec/src/values/value_spec.dart';
import 'package:fiber_app_spec/src/values/variant_spec.dart';
import 'package:fiber_app_spec/src/widgets/components/component_spec.dart';
import 'package:fiber_app_spec/src/widgets/components/node_spec.dart';
import 'package:fiber_app_spec/src/widgets/facets/facet_spec.dart';
import 'package:fiber_app_spec/src/widgets/slot_spec.dart';
import 'package:fiber_app_spec/src/widgets/styles/style_spec.dart';
import 'package:fiber_app_spec/src/widgets/variants/variant_source.dart';
import 'package:fiber_app_spec/src/widgets/variants/widget_variants_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:meta/meta.dart';

/// Finds what does not hold together in the content of a description.
@internal
final class SpecChecker {
  /// The types every description knows without declaring them.
  static const List<String> builtInTypes = <String>[
    'bool',
    'int',
    'double',
    'num',
    'String',
    'Object',
    'dynamic',
    'void',
    'List',
  ];

  static const List<String> _numberTypes = <String>['int', 'double', 'num'];

  static const List<String> _wrapperTypes = <String>['States', 'StateValues', 'Responsive', 'List'];

  final List<FacetSpec> _facets;
  final List<StyleSpec> _styles;
  final List<WidgetSpec> _widgets;
  final List<ThemePartSpec> _themeParts;
  final List<ValueSpec> _values;
  final List<EnumSpec> _enums;
  final List<ComponentSpec> _components;
  final List<String> _states;
  final AppSpec _app;
  final List<SpecProblem> _problems = <SpecProblem>[];
  final Set<String> _knownTypes = <String>{};

  /// A checker of the given content.
  SpecChecker({
    required this._facets,
    required this._styles,
    required this._widgets,
    required this._themeParts,
    required this._values,
    required this._enums,
    this._components = const <ComponentSpec>[],
    this._states = const <String>[],
    this._app = const AppSpec(),
  });

  /// Every problem of the content, in the order of the description.
  List<SpecProblem> check() {
    _problems.clear();
    _prepare();
    _unique('facets', _facets.map((facet) => facet.name));
    _unique('types', <String>[for (final value in _values) value.name, for (final value in _enums) value.name]);
    _unique('styles', _styles.map((style) => style.name));
    _unique('widgets', _widgets.map((widget) => widget.name));
    _unique('themeParts', _themeParts.map((part) => part.name));
    for (final facet in _facets) {
      _fields('facets[${facet.name}]', facet.fields, owner: facet.families);
    }
    for (final value in _values) {
      final path = 'values[${value.name}]';
      _fields(path, value.fields, owner: PlatformFamily.values, typeParameters: value.typeParameters);
      _unique('$path.variants', value.variants.map((variant) => variant.name));
      for (final variant in value.variants) {
        _fields(
          '$path.variants[${variant.name}]',
          variant.fields,
          owner: PlatformFamily.values,
          typeParameters: value.typeParameters,
        );
      }
    }
    for (final value in _enums) {
      _unique('enums[${value.name}].values', value.valueNames);
      for (final item in value.values) {
        _availability('enums[${value.name}].values[${item.name}]', item.availability, item.fallback);
      }
    }
    _checkStyles();
    _checkWidgets();
    _checkThemeParts();
    _checkComponents();
    _checkApp();
    return List<SpecProblem>.unmodifiable(_problems);
  }

  /// The problems of [standard], written at [path] for [families]: the tokens it names, the types it builds and the
  /// fields it gives them, as for a standard value of the description.
  List<SpecProblem> standardProblems(
    String path,
    StandardValue standard, {
    List<PlatformFamily> families = const <PlatformFamily>[],
  }) {
    _problems.clear();
    _prepare();
    _standard(path, standard, families: families);
    return List<SpecProblem>.unmodifiable(_problems);
  }

  void _prepare() {
    _knownTypes
      ..clear()
      ..addAll(builtInTypes)
      ..addAll(_values.map((value) => value.name))
      ..addAll(_enums.map((value) => value.name))
      ..addAll(_styles.map((style) => style.name))
      ..addAll(_facets.map((facet) => facet.className))
      ..addAll(<String>[
        for (final value in _values)
          for (final VariantSpec(:name) in value.variants) name,
      ]);
  }

  void _checkStyles() {
    final facetNames = _facets.map((facet) => facet.name).toSet();
    final styleNames = _styles.map((style) => style.name).toSet();
    for (final style in _styles) {
      final path = 'styles[${style.name}]';
      _unique('$path.facets', style.facets);
      _unique('$path.parts', style.parts.map((part) => part.name));
      for (final facet in style.facets) {
        if (!facetNames.contains(facet)) {
          _add(SpecProblemCode.unknownFacet, '$path.facets', 'names an unknown facet, "$facet".');
        }
      }
      for (final part in style.parts) {
        if (!styleNames.contains(part.style)) {
          _add(SpecProblemCode.unknownStyle, '$path.parts[${part.name}]', 'names an unknown style, "${part.style}".');
        }
      }
    }
  }

  void _checkWidgets() {
    _unique('widgets', <String>[
      for (final widget in _widgets) widget.name,
      for (final value in _components) value.name,
    ]);
    for (final widget in _widgets) {
      final path = 'widgets[${widget.name}]';
      if (widget.style case final style? when !_styles.any((known) => known.name == style)) {
        _add(SpecProblemCode.unknownStyle, '$path.style', 'names an unknown style, "$style".');
      }
      _variants(path, widget.variants);
      _parameters(path, widget.families, slots: widget.slots, content: widget.content, parameters: widget.parameters);
      for (final state in widget.states) {
        if (!_states.contains(state))
          _add(SpecProblemCode.unknownState, '$path.states', 'names an unknown state, "$state".');
      }
    }
  }

  void _checkApp() {
    _unique('app.sections', _app.sections.map((section) => section.name));
    _unique('app.targets', _app.targets.map((target) => target.id));
    for (final section in _app.sections) {
      _fields('app.sections[${section.name}]', section.fields, owner: section.families);
    }
  }

  void _availability(String path, Map<HostPlatform, Availability> availability, Map<HostPlatform, String> fallback) {
    for (final MapEntry(key: platform, value: kind) in availability.entries) {
      if (kind != Availability.full && !fallback.containsKey(platform)) {
        _add(
          SpecProblemCode.missingFallback,
          '$path.fallback',
          'does not say what happens on ${platform.name}, where it is ${kind.name}.',
        );
      }
    }
  }

  void _checkComponents() {
    for (final component in _components) {
      final path = 'components[${component.name}]';
      _variants(path, component.variants);
      _parameters(
        path,
        component.families,
        slots: component.slots,
        content: component.content,
        parameters: component.parameters,
      );
      _node('$path.tree', component.tree);
    }
  }

  void _variants(String path, WidgetVariantsSpec? variants) {
    if (variants == null) return;
    switch (variants.source) {
      case VariantSource.tokens:
        final tokens = variants.tokens;
        if (tokens == null || !_isTokenGroup(tokens)) {
          _add(
            SpecProblemCode.unknownToken,
            '$path.variants',
            'takes its variants from no part or group of the theme.',
          );
        }
        if (variants.parameter == null) {
          _add(SpecProblemCode.unknownMember, '$path.variants', 'names no parameter its tokens set.');
        }
      case VariantSource.icons:
        if (variants.parameter == null) {
          _add(SpecProblemCode.unknownMember, '$path.variants', 'names no parameter its icons set.');
        }
      case VariantSource.catalogue:
        break;
    }
    _unique('$path.variants.axes', variants.axes.map((axis) => axis.name));
    for (final axis in variants.axes) {
      _unique('$path.variants.axes[${axis.name}].values', axis.values);
      if (axis.defaultValue case final value? when !axis.values.contains(value)) {
        _add(
          SpecProblemCode.unknownMember,
          '$path.variants.axes[${axis.name}]',
          'takes "$value" by default, not one of its values.',
        );
      }
    }
  }

  void _parameters(
    String path,
    List<PlatformFamily> families, {
    required List<SlotSpec> slots,
    required List<FieldSpec> content,
    required List<FieldSpec> parameters,
  }) {
    _unique('$path.parameters', <String>[
      for (final slot in slots) slot.name,
      for (final field in content) field.name,
      for (final field in parameters) field.name,
    ]);
    for (final slot in slots) {
      for (final name in slot.accepts) {
        if (!_isBuildable(name)) {
          _add(SpecProblemCode.unknownWidget, '$path.slots[${slot.name}]', 'accepts an unknown widget, "$name".');
        }
      }
    }
    _fields('$path.content', content, owner: families, isUniqueChecked: false);
    _fields('$path.parameters', parameters, owner: families, isUniqueChecked: false);
  }

  bool _isBuildable(String name) =>
      _widgets.any((widget) => widget.name == name) || _components.any((component) => component.name == name);

  void _node(String path, NodeSpec node) {
    final nodePath = node.id.isEmpty ? path : '$path[${node.id}]';
    final name = node.widget ?? node.component;
    if ((node.widget == null) == (node.component == null)) {
      _add(SpecProblemCode.unknownWidget, nodePath, 'builds a widget or a component, and only one.');
    } else if (!_isBuildable(name!)) {
      _add(SpecProblemCode.unknownWidget, nodePath, 'builds an unknown widget, "$name".');
    } else {
      final widget = _widgetNamed(name);
      final component = _componentNamed(name);
      final slots = widget?.slots ?? component!.slots;
      final fields = <FieldSpec>[
        ...?widget?.content,
        ...?widget?.parameters,
        ...?component?.content,
        ...?component?.parameters,
      ];
      final facets = <String>[
        for (final style in _styles)
          if (style.name == widget?.style) ...style.facets,
      ];
      for (final key in node.slots.keys) {
        if (!slots.any((slot) => slot.name == key))
          _add(SpecProblemCode.unknownMember, nodePath, 'fills "$key", which $name does not have.');
      }
      for (final key in <String>[...node.content.keys, ...node.parameters.keys]) {
        if (fieldIn(fields, key) == null)
          _add(SpecProblemCode.unknownMember, nodePath, 'sets "$key", which $name does not have.');
      }
      for (final key in node.facets.keys) {
        if (!facets.contains(key))
          _add(SpecProblemCode.unknownFacet, nodePath, 'sets "$key", which $name does not take.');
      }
    }
    for (final value in node.values) {
      _standard(nodePath, value);
    }
    for (final MapEntry(:key, value: children) in node.slots.entries) {
      for (var index = 0; index < children.length; index++) {
        _node('$nodePath.slots[$key][$index]', children[index]);
      }
    }
  }

  WidgetSpec? _widgetNamed(String name) {
    for (final widget in _widgets) {
      if (widget.name == name) return widget;
    }
    return null;
  }

  ComponentSpec? _componentNamed(String name) {
    for (final component in _components) {
      if (component.name == name) return component;
    }
    return null;
  }

  void _checkThemeParts() {
    for (final part in _themeParts) {
      final path = 'themeParts[${part.name}]';
      if (part.entryType case final type?) _type('$path.entryType', type, const <String>[]);
      _fields(path, part.fields, owner: part.families);
      _unique('$path.groups', part.groups.map((group) => group.name));
      for (final group in part.groups) {
        if (group.entryType case final type?) _type('$path.groups[${group.name}].entryType', type, const <String>[]);
        _fields('$path.groups[${group.name}]', group.fields, owner: part.families);
      }
    }
  }

  void _fields(
    String path,
    List<FieldSpec> fields, {
    required List<PlatformFamily> owner,
    List<String> typeParameters = const <String>[],
    bool isUniqueChecked = true,
  }) {
    if (isUniqueChecked) _unique('$path.fields', fields.map((field) => field.name));
    for (final field in fields) {
      final fieldPath = '$path.fields[${field.name}]';
      _type('$fieldPath.type', field.type, typeParameters);
      _default(fieldPath, field);
      _bounds(fieldPath, field);
      for (final token in field.tokens) {
        if (!_isTokenGroup(token))
          _add(SpecProblemCode.unknownToken, '$fieldPath.tokens', 'names an unknown part or group, "$token".');
      }
      for (final family in field.families ?? const <PlatformFamily>[]) {
        if (!owner.contains(family)) {
          _add(
            SpecProblemCode.familyOutsideOwner,
            '$fieldPath.families',
            'names ${family.name}, which its owner is not written for.',
          );
        }
      }
      _availability(fieldPath, field.availability, field.fallback);
      for (final target in field.targets) {
        if (_app.targetNamed(target) == null) {
          _add(SpecProblemCode.unknownTarget, '$fieldPath.targets', 'names an unknown native target, "$target".');
        }
      }
    }
  }

  void _type(String path, TypeSpec type, List<String> typeParameters) {
    for (final name in type.names) {
      if (!_knownTypes.contains(name) && !typeParameters.contains(name)) {
        _add(SpecProblemCode.unknownType, path, '"${type.source}" names an unknown type, "$name".');
      }
    }
  }

  void _default(String path, FieldSpec field) {
    final type = field.type;
    final name = type is NamedTypeSpec ? type.name : '';
    final reason = switch (field.defaultValue) {
      BoolDefault() when name != 'bool' => 'true or false',
      NumberDefault() when !_numberTypes.contains(name) => 'a number',
      EnumDefault(:final value) => _enumDefaultProblem(name, value),
      _ => null,
    };
    if (reason != null) {
      _add(SpecProblemCode.defaultMismatch, '$path.default', 'is $reason, which does not fit "${type.source}".');
    }
  }

  String? _enumDefaultProblem(String typeName, String value) {
    for (final candidate in _enums) {
      if (candidate.name == typeName) {
        return candidate.valueNames.contains(value) ? null : '"$value", not a value of $typeName,';
      }
    }
    return 'the name "$value"';
  }

  void _bounds(String path, FieldSpec field) {
    final isBounded = field.min != null || field.max != null || field.unit != null;
    if (!isBounded) return;
    if (!_isNumber(field.type)) {
      _add(SpecProblemCode.invalidBounds, path, 'has bounds or a unit, but "${field.type.source}" holds no number.');
    }
    if (field case FieldSpec(:final num min, :final num max) when min > max) {
      _add(SpecProblemCode.invalidBounds, path, 'has a minimum of $min above its maximum of $max.');
    }
  }

  bool _isNumber(TypeSpec type) {
    if (type is! NamedTypeSpec) return false;
    if (_numberTypes.contains(type.name)) return true;
    return _wrapperTypes.contains(type.name) && type.arguments.length == 1 && _isNumber(type.arguments.single);
  }

  /// A read of the theme in Dart code, such as `Theme.sizes.icon.medium`: the part, then the names after it.
  static final RegExp _themeRead = RegExp(r'\bTheme\.([a-z][A-Za-z0-9]*(?:\.[a-z][A-Za-z0-9]*)+)');

  static List<String> _codesOf(StandardValue value) => <String>[
    if (value case CodeStandard(:final code)) code,
    for (final child in value.children) ..._codesOf(child),
  ];

  /// Whether [names], a read of the theme such as `sizes.icon.medium`, starts with a token the theme holds: a field of
  /// its part, or a field of a group of its part. A name that is not a part, such as a method, is left to the analyzer.
  bool _hasThemeToken(List<String> names) {
    final part = _themeParts.where((candidate) => candidate.name == names.first).firstOrNull;
    if (part == null) return true;
    if (part.fieldNamed(names[1]) != null) return true;
    final group = part.groupNamed(names[1]);
    return group != null && names.length > 2 && group.fieldNamed(names[2]) != null;
  }

  /// The families that have the token at [path], a known one: those of its field, or else those of its part.
  List<PlatformFamily> _familiesOfToken(String path) {
    final names = path.split('.');
    final part = _themeParts.firstWhere((candidate) => candidate.name == names.first);
    final field = names.length == 2 ? part.fieldNamed(names[1]) : part.groupNamed(names[1])?.fieldNamed(names[2]);
    return field?.families ?? part.families;
  }

  void _standard(String path, StandardValue standard, {List<PlatformFamily> families = const <PlatformFamily>[]}) {
    for (final code in _codesOf(standard)) {
      for (final match in _themeRead.allMatches(code)) {
        final names = match.group(1)!.split('.');
        if (!_hasThemeToken(names)) {
          _add(
            SpecProblemCode.unknownToken,
            path,
            'reads Theme.${match.group(1)} in "$code", which the theme does not have.',
          );
        }
      }
    }
    for (final token in standard.tokens) {
      if (tokenClassIn(_themeParts, token) == null) {
        _add(SpecProblemCode.unknownToken, path, 'names an unknown token of the theme, "$token".');
        continue;
      }
      final holders = _familiesOfToken(token);
      for (final family in families) {
        if (!holders.contains(family)) {
          _add(SpecProblemCode.unknownToken, path, 'names "$token", which the ${family.name} family does not have.');
        }
      }
    }
    for (final object in standard.objects) {
      final names = _memberNames(object);
      if (names == null) {
        if (!_knownTypes.contains(object.type)) {
          _add(SpecProblemCode.unknownType, path, 'builds an unknown type, "${object.type}".');
        }
        continue;
      }
      for (final name in object.fields.keys) {
        if (!names.contains(name)) {
          _add(SpecProblemCode.unknownMember, path, 'gives "$name", which ${object.type} does not have.');
        }
      }
    }
    _members(path, standard);
  }

  void _members(String path, StandardValue standard) {
    switch (standard) {
      case EnumStandard(:final type, :final value):
        for (final candidate in _enums) {
          if (candidate.name == type && candidate.values.isNotEmpty && !candidate.valueNames.contains(value)) {
            _add(SpecProblemCode.unknownMember, path, 'names "$value", which is not a value of $type.');
          }
        }
      case EnumSetStandard(:final type, :final values):
        for (final candidate in _enums) {
          for (final value in values) {
            if (candidate.name == type && candidate.values.isNotEmpty && !candidate.valueNames.contains(value)) {
              _add(SpecProblemCode.unknownMember, path, 'names "$value", which is not a value of $type.');
            }
          }
        }
      case InstanceStandard(:final component) when !_components.any((known) => known.name == component):
        _add(SpecProblemCode.unknownWidget, path, 'builds an unknown component, "$component".');
      default:
        break;
    }
    for (final child in standard.children) {
      _members(path, child);
    }
  }

  /// The names of the fields [object] may give, or null when the description does not list them.
  List<String>? _memberNames(ObjectStandard object) {
    for (final widget in _widgets) {
      if (widget.rawWidget == object.type && widget.isGenerated) {
        return <String>[
          for (final slot in widget.slots) slot.name,
          ..._names(widget.content),
          ..._names(widget.parameters),
          ?widget.variants?.parameter,
        ];
      }
    }
    for (final style in _styles) {
      if (style.name == object.type) return <String>[...style.facets, for (final part in style.parts) part.name];
    }
    for (final facet in _facets) {
      if (facet.className == object.type) return _names(facet.fields);
    }
    for (final value in _values) {
      if (value.name == object.type) {
        if (value.kind == ValueKind.data) return _names(value.fields);
        if (value.kind != ValueKind.sealed) return null;
        for (final variant in value.variants) {
          if (object.constructor != null && variant.constructor == object.constructor) return _names(variant.fields);
        }
        return null;
      }
      for (final variant in value.variants) {
        if (variant.name == object.type) return _names(variant.fields);
      }
    }
    return null;
  }

  bool _isTokenGroup(String path) {
    final names = path.split('.');
    for (final part in _themeParts) {
      if (part.name != names.first) continue;
      if (names.length == 1) return true;
      if (names.length == 2 && part.groupNamed(names[1]) != null) return true;
    }
    return false;
  }

  static List<String> _names(List<FieldSpec> fields) => <String>[for (final field in fields) field.name];

  void _unique(String path, Iterable<String> names) {
    final seen = <String>{};
    for (final name in names) {
      if (!seen.add(name)) _add(SpecProblemCode.duplicateName, path, '"$name" is written twice.');
    }
  }

  void _add(SpecProblemCode code, String path, String message) =>
      _problems.add(SpecProblem(code: code, path: path, message: message));
}
