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
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/theme/theme_part_spec.dart';
import 'package:fiber_app_spec/src/values/enums/enum_spec.dart';
import 'package:fiber_app_spec/src/values/value_spec.dart';
import 'package:fiber_app_spec/src/widgets/components/component_spec.dart';
import 'package:fiber_app_spec/src/widgets/facets/facet_spec.dart';
import 'package:fiber_app_spec/src/widgets/styles/style_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:meta/meta.dart';

/// The content of a description a check reads, with the lookups the rules share.
@internal
final class SpecIndex {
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

  /// Every facet.
  final List<FacetSpec> facets;

  /// Every style.
  final List<StyleSpec> styles;

  /// Every widget.
  final List<WidgetSpec> widgets;

  /// Every part of the theme.
  final List<ThemePartSpec> themeParts;

  /// Every value, those of the app included.
  final List<ValueSpec> values;

  /// Every enum, those of the app included.
  final List<EnumSpec> enums;

  /// Every component.
  final List<ComponentSpec> components;

  /// Every state a widget may name.
  final List<String> states;

  /// The settings of the shell of an app.
  final AppSpec app;

  /// Every name of a type a field may take: the built-in types, the values, the enums, the styles, the classes of
  /// the facets and the variants of the values.
  final List<String> knownTypes;

  /// The index of the given content.
  SpecIndex({
    required this.facets,
    required this.styles,
    required this.widgets,
    required this.themeParts,
    required this.values,
    required this.enums,
    required this.components,
    required this.states,
    required this.app,
  }) : knownTypes = <String>[
         ...builtInTypes,
         for (final value in values) value.name,
         for (final value in enums) value.name,
         for (final style in styles) style.name,
         for (final facet in facets) facet.className,
         for (final value in values.whereType<SealedValueSpec>())
           for (final variant in value.variants) variant.name,
       ];

  /// The widget named [name], or null when there is none.
  WidgetSpec? widgetNamed(String name) => widgets.where((widget) => widget.name == name).firstOrNull;

  /// The component named [name], or null when there is none.
  ComponentSpec? componentNamed(String name) => components.where((component) => component.name == name).firstOrNull;

  /// The enum named [name], or null when there is none.
  EnumSpec? enumNamed(String name) => enums.where((value) => value.name == name).firstOrNull;

  /// Whether a widget or a component is named [name].
  bool isBuildable(String name) => widgetNamed(name) != null || componentNamed(name) != null;

  /// Whether [path] names a part of the theme, such as `spacing`, or a group of a part, such as `colors.action`.
  bool isTokenGroup(String path) {
    final names = path.split('.');
    for (final part in themeParts) {
      if (part.name != names.first) continue;
      if (names.length == 1) return true;
      if (names.length == 2 && part.groupNamed(names[1]) != null) return true;
    }
    return false;
  }

  /// Whether [names], a read of the theme such as `sizes.icon.medium`, starts with a token the theme holds: a field of
  /// its part, or a field of a group of its part. A name that is not a part, such as a method, is left to the analyzer.
  bool hasThemeToken(List<String> names) {
    final part = themeParts.where((candidate) => candidate.name == names.first).firstOrNull;
    if (part == null) return true;
    if (part.fieldNamed(names[1]) != null) return true;
    final group = part.groupNamed(names[1]);
    return group != null && names.length > 2 && group.fieldNamed(names[2]) != null;
  }

  /// The families that have the token at [path], a known one: those of its field, or else those of its part.
  List<PlatformFamily> familiesOfToken(String path) {
    final names = path.split('.');
    final part = themeParts.firstWhere((candidate) => candidate.name == names.first);
    final field = names.length == 2 ? part.fieldNamed(names[1]) : part.groupNamed(names[1])?.fieldNamed(names[2]);
    return field?.families ?? part.families;
  }
}
