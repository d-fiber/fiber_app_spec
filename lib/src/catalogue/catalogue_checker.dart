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
import 'package:fiber_app_spec/src/catalogue/catalogue.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_values.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_widget.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/spec/spec_checker.dart';
import 'package:fiber_app_spec/src/spec/spec_problem.dart';
import 'package:fiber_app_spec/src/spec/spec_problem_code.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/theme/theme_part_spec.dart';
import 'package:fiber_app_spec/src/widgets/variant_source.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:meta/meta.dart';

/// Finds what does not fit a description in a catalogue.
@internal
final class CatalogueChecker {
  static final RegExp _partInstance = RegExp(r'\bconst\s+([A-Z][A-Za-z0-9]*)\s*\(\s*\)');

  static final RegExp _literalMotion = RegExp(r'\b(Duration|Cubic|SpringDescription)\s*\(');

  final Spec _spec;
  final Catalogue _catalogue;
  final SpecChecker _checker;
  final List<SpecProblem> _problems = <SpecProblem>[];

  /// A checker of [_catalogue] against [_spec].
  CatalogueChecker(this._spec, this._catalogue) : _checker = _spec.checker;

  /// Every problem of the catalogue, its theme first, then its widgets in their order.
  List<SpecProblem> check() {
    _problems.clear();
    for (final MapEntry(key: name, value: part) in _catalogue.theme.entries) {
      _themePart('theme[$name]', name, part.families);
    }
    for (final MapEntry(key: name, value: widget) in _catalogue.widgets.entries) {
      _widget('widgets[$name]', name, widget);
    }
    return List<SpecProblem>.unmodifiable(_problems);
  }

  void _themePart(String path, String name, Map<PlatformFamily, Map<String, StandardValue>> families) {
    final part = _spec.themePartNamed(name);
    if (part == null) {
      _add(SpecProblemCode.unknownThemePart, path, 'names a part the theme does not have.');
      return;
    }
    if (part.deprecated case final reason?) {
      _add(SpecProblemCode.unknownThemePart, path, 'is deprecated: $reason');
      return;
    }
    for (final MapEntry(key: family, value: values) in families.entries) {
      final familyPath = '$path.${family.name}';
      if (!part.families.contains(family)) {
        _add(SpecProblemCode.familyOutsideOwner, familyPath, 'names ${family.name}, which $name is not written for.');
        continue;
      }
      final fields = _fieldsOf(part);
      for (final MapEntry(key: key, value: value) in values.entries) {
        final field = fields[key];
        if (field == null) {
          _add(SpecProblemCode.unknownMember, '$familyPath[$key]', 'names a token $name does not have.');
          continue;
        }
        _standard('$familyPath[$key]', value, family);
      }
      for (final MapEntry(key: key, value: field) in fields.entries) {
        final isWritten = field.families?.contains(family) ?? true;
        if (isWritten && !values.containsKey(key)) {
          _add(SpecProblemCode.missingValue, familyPath, 'gives no value to $name.$key.');
        }
      }
    }
  }

  static Map<String, FieldSpec> _fieldsOf(ThemePartSpec part) => <String, FieldSpec>{
    for (final field in part.fields) field.name: field,
    for (final group in part.groups)
      for (final field in group.fields) '${group.name}.${field.name}': field,
  };

  void _widget(String path, String name, CatalogueWidget widget) {
    final spec = _spec.widgetNamed(name);
    if (spec == null || !spec.isGenerated) {
      _add(SpecProblemCode.unknownWidget, path, 'names a widget fiber_app does not generate.');
      return;
    }
    for (final MapEntry(key: family, value: values) in widget.defaults.entries) {
      _values('$path.defaults.${family.name}', spec, family, values, type: spec.rawWidget);
    }
    final source = spec.variants?.source ?? VariantSource.catalogue;
    if (widget.variants.isNotEmpty && source != VariantSource.catalogue) {
      _add(
        SpecProblemCode.unknownVariant,
        '$path.variants',
        'gives variants to a widget that takes them from ${source.name}.',
      );
      return;
    }
    if (spec.variants?.unnamed case final unnamed? when source == VariantSource.catalogue) {
      if (!widget.variants.containsKey(unnamed)) {
        _add(
          SpecProblemCode.unknownVariant,
          '$path.variants',
          'has no "$unnamed", the variant of the unnamed constructor.',
        );
      }
    }
    for (final MapEntry(key: variantName, value: variant) in widget.variants.entries) {
      final variantPath = '$path.variants[$variantName]';
      if (variant.extendsVariant case final parent?) {
        if (!widget.variants.containsKey(parent)) {
          _add(
            SpecProblemCode.unknownVariant,
            '$variantPath.extends',
            'names a variant $name does not have, "$parent".',
          );
        } else if (widget.isCircular(variantName)) {
          _add(SpecProblemCode.unknownVariant, '$variantPath.extends', 'comes back to $variantName.');
        }
      }
      for (final MapEntry(key: family, value: values) in variant.families.entries) {
        _values('$variantPath.${family.name}', spec, family, values, type: spec.style ?? spec.rawWidget);
      }
    }
  }

  void _values(String path, WidgetSpec widget, PlatformFamily family, CatalogueValues values, {required String type}) {
    if (!widget.families.contains(family)) {
      _add(SpecProblemCode.familyOutsideOwner, path, 'names ${family.name}, which ${widget.name} is not written for.');
      return;
    }
    if (values.all case final all?) _object('$path.all', all, family, type: type);
    for (final MapEntry(key: platform, value: object) in values.platforms.entries) {
      final platformPath = '$path.${platform.name}';
      if (platform.family != family || family == PlatformFamily.web) {
        _add(
          SpecProblemCode.familyOutsideOwner,
          platformPath,
          family == PlatformFamily.web
              ? 'gives a platform of the web, which takes only "all".'
              : 'names ${platform.name}, which is not a platform of ${family.name}.',
        );
        continue;
      }
      _object(platformPath, object, family, type: type);
    }
  }

  void _object(String path, ObjectStandard object, PlatformFamily family, {required String type}) {
    if (object.type != type) {
      _add(SpecProblemCode.unknownType, path, 'builds ${object.type}, where $type is expected.');
    }
    _standard(path, object, family);
    _motion(path, object);
  }

  void _standard(String path, StandardValue value, PlatformFamily family) {
    _problems.addAll(_checker.standardProblems(path, value, families: <PlatformFamily>[family]));
    for (final code in _codesOf(value)) {
      for (final match in _partInstance.allMatches(code)) {
        final className = match.group(1)!;
        if (_isPartClass(className)) {
          _add(SpecProblemCode.partInstance, path, 'builds $className in "$code": read the token through Theme.');
        }
      }
    }
  }

  void _motion(String path, StandardValue value) {
    switch (value) {
      case DurationStandard():
        _add(SpecProblemCode.literalMotion, path, 'writes a duration by hand: name a token of durations.');
      case CubicStandard():
        _add(SpecProblemCode.literalMotion, path, 'writes a curve by hand: name a token of easings.');
      case CodeStandard(:final code) when _literalMotion.hasMatch(code):
        _add(SpecProblemCode.literalMotion, path, 'writes a motion by hand in "$code": name a token of the theme.');
      default:
        break;
    }
    for (final child in value.children) {
      _motion(path, child);
    }
  }

  static List<String> _codesOf(StandardValue value) => <String>[
    if (value case CodeStandard(:final code)) code,
    for (final child in value.children) ..._codesOf(child),
  ];

  bool _isPartClass(String className) {
    for (final part in _spec.themeParts) {
      if (part.className == className || part.baseClass == className) return true;
      for (final group in part.groups) {
        if (group.className == className || group.baseClass == className) return true;
      }
    }
    return false;
  }

  void _add(SpecProblemCode code, String path, String message) =>
      _problems.add(SpecProblem(code: code, path: path, message: message));
}
