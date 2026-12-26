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

import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/checking/context/check_context.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/standards/standard_codes.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/theme/token_class.dart';
import 'package:fiber_app_spec/src/values/value_spec.dart';
import 'package:fiber_app_spec/src/widgets/variants/widget_variants_spec.dart';
import 'package:meta/meta.dart';

/// Checks a standard value against the description: the theme it reads, the tokens it names, the types it builds,
/// the fields it gives them and the enum values it names.
@internal
final class StandardChecker {
  /// A read of the theme in Dart code, such as `Theme.sizes.icon.medium`: the part, then the names after it.
  static final RegExp _themeRead = RegExp(r'\bTheme\.([a-z][A-Za-z0-9]*(?:\.[a-z][A-Za-z0-9]*)+)');
  final CheckContext _context;

  /// A checker that collects into [_context].
  const StandardChecker(this._context);

  /// Checks [standard], written at [path] for [families].
  void check({
    required StandardValue standard,
    required String path,
    List<PlatformFamily> families = const <PlatformFamily>[],
  }) {
    _themeReads(standard: standard, path: path);
    _tokens(standard: standard, path: path, families: families);
    _objects(standard: standard, path: path);
    _members(standard: standard, path: path);
  }

  void _themeReads({required StandardValue standard, required String path}) {
    for (final code in codesOf(standard)) {
      for (final match in _themeRead.allMatches(code)) {
        final names = match.group(1)!.split('.');
        if (!_context.index.hasThemeToken(names)) {
          _context.add(
            code: SpecProblemCode.unknownToken,
            path: path,
            message: 'reads Theme.${match.group(1)} in "$code", which the theme does not have.',
          );
        }
      }
    }
  }

  void _tokens({required StandardValue standard, required String path, required List<PlatformFamily> families}) {
    for (final token in standard.tokens) {
      if (tokenClassIn(parts: _context.index.themeParts, path: token) == null) {
        _context.add(
          code: SpecProblemCode.unknownToken,
          path: path,
          message: 'names an unknown token of the theme, "$token".',
        );
        continue;
      }
      final holders = _context.index.familiesOfToken(token);
      for (final family in families) {
        if (!holders.contains(family)) {
          _context.add(
            code: SpecProblemCode.unknownToken,
            path: path,
            message: 'names "$token", which the ${family.name} family does not have.',
          );
        }
      }
    }
  }

  void _objects({required StandardValue standard, required String path}) {
    for (final object in standard.objects) {
      final names = _memberNames(object);
      if (names == null) {
        if (!_context.index.knownTypes.contains(object.type)) {
          _context.add(
            code: SpecProblemCode.unknownType,
            path: path,
            message: 'builds an unknown type, "${object.type}".',
          );
        }
        continue;
      }
      for (final name in object.fields.keys) {
        if (!names.contains(name)) {
          _context.add(
            code: SpecProblemCode.unknownMember,
            path: path,
            message: 'gives "$name", which ${object.type} does not have.',
          );
        }
      }
    }
  }

  void _members({required StandardValue standard, required String path}) {
    switch (standard) {
      case EnumStandard(:final type, :final value):
        _enumValues(values: <String>[value], path: path, type: type);
      case EnumSetStandard(:final type, :final values):
        _enumValues(values: values, path: path, type: type);
      case InstanceStandard(:final component) when _context.index.componentNamed(component) == null:
        _context.add(
          code: SpecProblemCode.unknownWidget,
          path: path,
          message: 'builds an unknown component, "$component".',
        );
      default:
        break;
    }
    for (final child in standard.children) {
      _members(standard: child, path: path);
    }
  }

  void _enumValues({required List<String> values, required String path, required String type}) {
    for (final candidate in _context.index.enums) {
      for (final value in values) {
        if (candidate.name == type && candidate.values.isNotEmpty && !candidate.valueNames.contains(value)) {
          _context.add(
            code: SpecProblemCode.unknownMember,
            path: path,
            message: 'names "$value", which is not a value of $type.',
          );
        }
      }
    }
  }

  /// The names of the fields [object] may give, or null when the description does not list them.
  List<String>? _memberNames(ObjectStandard object) {
    final index = _context.index;
    for (final widget in index.widgets) {
      if (widget.rawWidget == object.type && widget.isGenerated) {
        return <String>[
          for (final slot in widget.slots) slot.name,
          ..._names(widget.content),
          ..._names(widget.parameters),
          ...switch (widget.variants) {
            TokenVariantsSpec(:final parameter) || IconVariantsSpec(:final parameter) => <String>[parameter],
            CatalogueVariantsSpec() || null => const <String>[],
          },
        ];
      }
    }
    for (final style in index.styles) {
      if (style.name == object.type) return <String>[...style.facets, for (final part in style.parts) part.name];
    }
    for (final facet in index.facets) {
      if (facet.className == object.type) return _names(facet.fields);
    }
    for (final value in index.values) {
      if (value.name == object.type) {
        return switch (value) {
          DataValueSpec(:final fields) => _names(fields),
          SealedValueSpec(:final variants) => switch (variants
              .where((variant) => object.constructor != null && variant.constructor == object.constructor)
              .firstOrNull) {
            final variant? => _names(variant.fields),
            null => null,
          },
          ExtendedValueSpec() || ExternalValueSpec() => null,
        };
      }
      if (value case SealedValueSpec(:final variants)) {
        for (final variant in variants) {
          if (variant.name == object.type) return _names(variant.fields);
        }
      }
    }
    return null;
  }

  static List<String> _names(List<FieldSpec> fields) => fields.map((field) => field.name).toList();
}
