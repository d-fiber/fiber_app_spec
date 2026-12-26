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
import 'package:fiber_app_spec/src/catalogue/family_catalogue.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/editable_facet.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/family_widget.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/checking/spec_checker.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/theme/theme_part_spec.dart';
import 'package:fiber_app_spec/src/widgets/facets/facet_spec.dart';
import 'package:fiber_app_spec/src/widgets/styles/style_spec.dart';
import 'package:fiber_app_spec/src/widgets/variants/variant_source.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:meta/meta.dart';

/// Finds what does not fit a description in the catalogue of one family.
@internal
final class CatalogueChecker {
  static final RegExp _partInstance = RegExp(r'\bconst\s+([A-Z][A-Za-z0-9]*)\s*\(\s*\)');

  static final RegExp _literalMotion = RegExp(r'\b(Duration|Cubic|SpringDescription)\s*\(');

  final Spec _spec;
  final FamilyCatalogue _file;
  final SpecChecker _checker;
  final List<SpecProblem> _problems = <SpecProblem>[];

  /// A checker of the theme and the widgets of [_file] against [_spec].
  CatalogueChecker(this._spec, this._file) : _checker = _spec.checker;

  PlatformFamily get _family => _file.family;

  /// Every problem of the file, its theme first, then its widgets in their order.
  List<SpecProblem> check() {
    _problems.clear();
    for (final MapEntry(key: name, value: values) in _file.theme.entries) {
      _themePart('theme[$name]', name, values);
    }
    for (final MapEntry(key: name, value: widget) in _file.widgets.entries) {
      _widget('widgets[$name]', name, widget);
    }
    return List<SpecProblem>.unmodifiable(_problems);
  }

  void _themePart(String path, String name, Map<String, StandardValue> values) {
    final part = _spec.themePartNamed(name);
    if (part == null) {
      _add(SpecProblemCode.unknownThemePart, path, 'names a part the theme does not have.');
      return;
    }
    if (!part.families.contains(_family)) {
      _add(SpecProblemCode.familyOutsideOwner, path, 'names ${_family.name}, which $name is not written for.');
      return;
    }
    final fields = _fieldsOf(part);
    for (final MapEntry(key: key, value: value) in values.entries) {
      final field = fields[key];
      if (field == null) {
        _add(SpecProblemCode.unknownMember, '$path[$key]', 'names a token $name does not have.');
        continue;
      }
      _platformMaps('$path[$key]', value);
      _standard('$path[$key]', value);
    }
    for (final MapEntry(key: key, value: field) in fields.entries) {
      final isWritten = field.families?.contains(_family) ?? true;
      if (isWritten && !values.containsKey(key)) {
        _add(SpecProblemCode.missingValue, path, 'gives no value to $name.$key.');
      }
    }
  }

  static Map<String, FieldSpec> _fieldsOf(ThemePartSpec part) => <String, FieldSpec>{
    for (final field in part.fields) field.name: field,
    for (final group in part.groups)
      for (final field in group.fields) '${group.name}.${field.name}': field,
  };

  void _widget(String path, String name, FamilyWidget widget) {
    final spec = _spec.widgetNamed(name);
    if (spec == null || !spec.isGenerated) {
      _add(SpecProblemCode.unknownWidget, path, 'names a widget fiber_app does not generate.');
      return;
    }
    _facets(path, spec, widget.editableFacets);
    if (widget.defaults case final defaults?) {
      _values('$path.defaults', spec, defaults, type: spec.rawWidget, facets: widget.editableFacets);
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
      if (variant.values case final values?) {
        _values(variantPath, spec, values, type: spec.style ?? spec.rawWidget, facets: widget.editableFacets);
      }
    }
  }

  void _facets(String path, WidgetSpec widget, List<EditableFacet> facets) {
    final facetsPath = '$path.facets';
    if (!widget.families.contains(_family)) {
      _add(
        SpecProblemCode.familyOutsideOwner,
        facetsPath,
        'names ${_family.name}, which ${widget.name} is not written for.',
      );
      return;
    }
    final editable = _editableOf(widget);
    final seen = <String>[];
    for (var index = 0; index < facets.length; index++) {
      final name = facets[index].name;
      final entryPath = '$facetsPath[$index]';
      if (seen.contains(name)) {
        _add(SpecProblemCode.duplicateName, entryPath, 'lists $name a second time.');
        continue;
      }
      seen.add(name);
      if (!editable.containsKey(name)) {
        _add(
          SpecProblemCode.unknownFacet,
          entryPath,
          widget.style == null
              ? 'lists $name, which is not a parameter of ${widget.rawWidget}.'
              : 'lists $name, which is not a facet of ${widget.style} or of one of its parts.',
        );
        continue;
      }
      if (editable[name] case final facet? when !facet.isWrittenFor(_family)) {
        _add(SpecProblemCode.familyOutsideOwner, entryPath, 'lists $name, which is not written for ${_family.name}.');
      }
    }
  }

  Map<String, FacetSpec?> _editableOf(WidgetSpec widget) {
    final style = _spec.styleNamed(widget.style ?? '');
    return <String, FacetSpec?>{
      for (final field in <FieldSpec>[...widget.content, ...widget.parameters]) field.name: null,
      if (style != null) ...<String, FacetSpec?>{
        for (final name in style.facets) name: _spec.facetNamed(name),
        for (final part in style.parts)
          for (final name in _spec.styleNamed(part.style)?.facets ?? const <String>[])
            '${part.name}.$name': _spec.facetNamed(name),
      },
    };
  }

  void _listed(String path, WidgetSpec widget, ObjectStandard object, List<EditableFacet> facets) {
    final names = <String>[for (final facet in facets) facet.name];
    final style = _spec.styleNamed(widget.style ?? '');
    final isStyle = style != null && object.type == style.name;
    for (final MapEntry(key: name, value: value) in object.fields.entries) {
      final isPart = isStyle && _isPartOf(style, name) && value is ObjectStandard;
      final set = isPart ? <String>[for (final field in value.fields.keys) '$name.$field'] : <String>[name];
      for (final facet in set) {
        if (!names.contains(facet)) {
          _add(SpecProblemCode.unlistedFacet, path, 'sets $facet, which ${widget.name} does not list in its facets.');
        }
      }
    }
  }

  static bool _isPartOf(StyleSpec style, String name) => style.parts.any((part) => part.name == name);

  void _values(
    String path,
    WidgetSpec widget,
    ObjectStandard values, {
    required String type,
    required List<EditableFacet> facets,
  }) {
    if (!widget.families.contains(_family)) {
      _add(SpecProblemCode.familyOutsideOwner, path, 'names ${_family.name}, which ${widget.name} is not written for.');
      return;
    }
    _listed(path, widget, values, facets);
    _platformMaps(path, values);
    _object(path, values, type: type);
  }

  /// Finds each value under [path] not written once per platform of the family, around a value that is neither an
  /// object nor a list.
  void _platformMaps(String path, StandardValue value) {
    switch (value) {
      case ObjectStandard(:final positional, :final fields):
        for (var index = 0; index < positional.length; index++) {
          _platformMaps('$path.positional[$index]', positional[index]);
        }
        for (final MapEntry(:key, :value) in fields.entries) {
          _platformMaps('$path.$key', value);
        }
      case ListStandard(:final items):
        for (var index = 0; index < items.length; index++) {
          _platformMaps('$path[$index]', items[index]);
        }
      case PlatformMapStandard() when _family == PlatformFamily.web:
        _add(SpecProblemCode.platformMapOnWeb, path, 'is written per platform, where the web takes one value.');
      case PlatformMapStandard(:final values):
        _platformMap(path, values);
      default:
        if (_platforms.isNotEmpty) {
          final names = _platforms.map((platform) => platform.name).join(', ');
          _add(SpecProblemCode.missingPlatformMap, path, 'is written once, where ${_family.name} takes it for $names.');
        }
        _nestedMaps(path, value);
    }
  }

  List<HostPlatform> get _platforms => HostPlatform.keysOf(_family);

  void _platformMap(String path, Map<String, StandardValue> values) {
    for (final platform in _platforms) {
      if (!values.containsKey(platform.name)) {
        _add(SpecProblemCode.missingPlatform, path, 'gives no value for ${platform.name}.');
      }
    }
    for (final MapEntry(:key, :value) in values.entries) {
      final platformPath = '$path.$key';
      if (!_platforms.any((platform) => platform.name == key)) {
        _add(
          SpecProblemCode.unknownPlatform,
          platformPath,
          'names "$key", which is not a platform of ${_family.name}.',
        );
        continue;
      }
      if (value is ObjectStandard || value is ListStandard) {
        _add(
          SpecProblemCode.platformMapOnStructure,
          platformPath,
          'is an object or a list: write each of its values per platform instead.',
        );
        continue;
      }
      _nestedMaps(platformPath, value);
    }
  }

  void _nestedMaps(String path, StandardValue value) {
    if (value is PlatformMapStandard) {
      if (_family == PlatformFamily.web) {
        _add(SpecProblemCode.platformMapOnWeb, path, 'is written per platform, where the web takes one value.');
      } else {
        _add(SpecProblemCode.nestedPlatformMap, path, 'is written per platform inside a value: write it around it.');
      }
      return;
    }
    for (final child in value.children) {
      _nestedMaps(path, child);
    }
  }

  void _object(String path, ObjectStandard object, {required String type}) {
    if (object.type != type) {
      _add(SpecProblemCode.unknownType, path, 'builds ${object.type}, where $type is expected.');
    }
    _standard(path, object);
    _motion(path, object);
  }

  void _standard(String path, StandardValue value) {
    _checker.standardProblems(path, value, families: <PlatformFamily>[_family]).forEach(_addOnce);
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
      _addOnce(SpecProblem(code: code, path: path, message: message));

  /// Adds [problem] unless it is already found, as a value written the same for each platform finds it once each.
  void _addOnce(SpecProblem problem) {
    if (!_problems.contains(problem)) _problems.add(problem);
  }
}
